# Week 77a: Every Line and Every Step in GDB

This is the second notebook of [Week 77](WEEK077.md), *The WAD File: Header, Lumps and Directory*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `all.asm`: the source code

```nasm
;
; FILE: all.asm
;
; DESCRIPTION:
; Loads three WAD files and finds two maps with the same name.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Find_Lump                                                ; finds a lump by its name
extern Lump_Count                                               ; number of lumps in the table
extern Lumps                                                    ; table with all lumps
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
File_Map:
  db        "../wads/book.wad", 0                               ; the map of this book
Form_Count:
  db        "lumps so far: %d", 10, 0                           ; line after each file
Form_Map:
  db        "MAP01 is entry %d", 10, 0                          ; line for the map
  align     8                                                   ; begin at a multiple of 8
Map_Name:
  dq        "MAP01"                                             ; the name as one number

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows that the file loaded last wins.
;
; @details Freedoom has a MAP01, too, and the book has another one.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [File_Base]                                    ; load the name of the file
  call      Add_Wad                                             ; colors, things and sounds
  lea       rcx, [Form_Count]                                   ; load address of the line
  mov       edx, [Lump_Count]                                   ; load the number of lumps
  call      printf                                              ; show it
  mov       rcx, [Map_Name]                                     ; load the name of the map
  call      Find_Lump                                           ; where is it now?
  test      rax, rax                                            ; is it there?
  jz        .main_Pop_Registers                                 ; branch if not
  lea       r10, [Lumps]                                        ; load address of the table
  sub       rax, r10                                            ; bytes before the entry
  xor       edx, edx                                            ; div needs edx
  mov       r10d, Lump_size                                     ; load the size of an entry
  div       r10                                                 ; now it is the number of the entry
  mov       edx, eax                                            ; load it
  lea       rcx, [Form_Map]                                     ; load address of the line
  call      printf                                              ; show it
  lea       rcx, [File_Pictures]                                ; load the name of the file
  call      Add_Wad                                             ; pictures for walls and floors
  lea       rcx, [Form_Count]                                   ; load address of the line
  mov       edx, [Lump_Count]                                   ; load the number of lumps
  call      printf                                              ; show it
  mov       rcx, [Map_Name]                                     ; load the name of the map
  call      Find_Lump                                           ; where is it now?
  test      rax, rax                                            ; is it there?
  jz        .main_Pop_Registers                                 ; branch if not
  lea       r10, [Lumps]                                        ; load address of the table
  sub       rax, r10                                            ; bytes before the entry
  xor       edx, edx                                            ; div needs edx
  mov       r10d, Lump_size                                     ; load the size of an entry
  div       r10                                                 ; now it is the number of the entry
  mov       edx, eax                                            ; load it
  lea       rcx, [Form_Map]                                     ; load address of the line
  call      printf                                              ; show it
  lea       rcx, [File_Map]                                     ; load the name of the file
  call      Add_Wad                                             ; the map
  lea       rcx, [Form_Count]                                   ; load address of the line
  mov       edx, [Lump_Count]                                   ; load the number of lumps
  call      printf                                              ; show it
  mov       rcx, [Map_Name]                                     ; load the name of the map
  call      Find_Lump                                           ; where is it now?
  test      rax, rax                                            ; is it there?
  jz        .main_Pop_Registers                                 ; branch if not
  lea       r10, [Lumps]                                        ; load address of the table
  sub       rax, r10                                            ; bytes before the entry
  xor       edx, edx                                            ; div needs edx
  mov       r10d, Lump_size                                     ; load the size of an entry
  div       r10                                                 ; now it is the number of the entry
  mov       edx, eax                                            ; load it
  lea       rcx, [Form_Map]                                     ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                        | **What it does**                                             |
| -------- | ------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                   | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `%include "engine.inc"`         | It puts the text of the file "engine.inc" here, as if you had typed it. |
| 16       | `extern Add_Wad`                | `Add_Wad` is not in this file. The linker finds it in another file. |
| 17       | `extern Find_Lump`              | `Find_Lump` is not in this file. The linker finds it in another file. |
| 18       | `extern Lump_Count`             | `Lump_Count` is not in this file. The linker finds it in a library. |
| 19       | `extern Lumps`                  | `Lumps` is not in this file. The linker finds it in a library. |
| 20       | `extern printf`                 | `printf` is not in this file. The linker finds it in a library. |
| 22       | `global main`                   | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 28       | `section .data`                 | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 29       | `File_Base:`                    | A name for the memory that follows. In the code, `File_Base` is the address of its first byte, and `[File_Base]` is what lies there. |
| 30       | `db "../wads/freedoom2.wad", 0` | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 31       | `File_Pictures:`                | A name for the memory that follows. In the code, `File_Pictures` is the address of its first byte, and `[File_Pictures]` is what lies there. |
| 32       | `db "../wads/otex.wad", 0`      | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 33       | `File_Map:`                     | A name for the memory that follows. In the code, `File_Map` is the address of its first byte, and `[File_Map]` is what lies there. |
| 34       | `db "../wads/book.wad", 0`      | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 35       | `Form_Count:`                   | A name for the memory that follows. In the code, `Form_Count` is the address of its first byte, and `[Form_Count]` is what lies there. |
| 36       | `db "lumps so far: %d", 10, 0`  | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 37       | `Form_Map:`                     | A name for the memory that follows. In the code, `Form_Map` is the address of its first byte, and `[Form_Map]` is what lies there. |
| 38       | `db "MAP01 is entry %d", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 39       | `align 8`                       | It leaves bytes empty until the address is divisible by 8.   |
| 40       | `Map_Name:`                     | A name for the memory that follows. In the code, `Map_Name` is the address of its first byte, and `[Map_Name]` is what lies there. |
| 41       | `dq "MAP01"`                    | It writes 1 group of up to 8 letters into memory. One `dq` has room for 8 letters. What is left over becomes 0. |
| 47       | `section .text`                 | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 57       | `main:`                         | The function `main` begins here. What it does: Shows that the file loaded last wins. |
| 58       | `.main_Push_Registers:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 59       | `sub rsp, 40`                   | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 60       | `lea rcx, [File_Base]`          | It works out the address of `File_Base` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 61       | `call Add_Wad`                  | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 62       | `lea rcx, [Form_Count]`         | It works out the address of `Form_Count` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 63       | `mov edx, [Lump_Count]`         | It goes to the memory at the place that is called `Lump_Count`, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 64       | `call printf`                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 65       | `mov rcx, [Map_Name]`           | It goes to the memory at the place that is called `Map_Name`, reads 8 bytes and copies them into `rcx`. The memory keeps its number. The old number in `rcx` is gone. No flag changes. |
| 66       | `call Find_Lump`                | It calls the function `Find_Lump`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Find_Lump`. When `Find_Lump` is done, its `ret` comes back to the next line. What `Find_Lump` does: Finds a lump by its name. |
| 67       | `test rax, rax`                 | It looks at `rax` without changing it. ZF becomes 1 if `rax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 68       | `jz .main_Pop_Registers`        | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Pop_Registers`. If no, it simply goes on with the next line. |
| 69       | `lea r10, [Lumps]`              | It works out the address of `Lumps` and puts this address into `r10`. It only calculates: it does not read the memory. No flag changes. |
| 70       | `sub rax, r10`                  | It subtracts the number in `r10` from `rax` (8 bytes). The difference stays in `rax`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 71       | `xor edx, edx`                  | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 72       | `mov r10d, Lump_size`           | It puts the number `Lump_size` (the bytes of one whole `Lump`) into `r10d`. The old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 73       | `div r10`                       | It divides the number in `rdx` and `rax` together by the number in `r10`. The quotient goes into `rax`, and what is left over goes into `rdx`. The flags mean nothing afterwards. |
| 74       | `mov edx, eax`                  | It copies the number in `eax` into `edx`. `eax` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 75       | `lea rcx, [Form_Map]`           | It works out the address of `Form_Map` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 76       | `call printf`                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 77       | `lea rcx, [File_Pictures]`      | It works out the address of `File_Pictures` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 78       | `call Add_Wad`                  | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 79       | `lea rcx, [Form_Count]`         | It works out the address of `Form_Count` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 80       | `mov edx, [Lump_Count]`         | It goes to the memory at the place that is called `Lump_Count`, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 81       | `call printf`                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 82       | `mov rcx, [Map_Name]`           | It goes to the memory at the place that is called `Map_Name`, reads 8 bytes and copies them into `rcx`. The memory keeps its number. The old number in `rcx` is gone. No flag changes. |
| 83       | `call Find_Lump`                | It calls the function `Find_Lump`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Find_Lump`. When `Find_Lump` is done, its `ret` comes back to the next line. What `Find_Lump` does: Finds a lump by its name. |
| 84       | `test rax, rax`                 | It looks at `rax` without changing it. ZF becomes 1 if `rax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 85       | `jz .main_Pop_Registers`        | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Pop_Registers`. If no, it simply goes on with the next line. |
| 86       | `lea r10, [Lumps]`              | It works out the address of `Lumps` and puts this address into `r10`. It only calculates: it does not read the memory. No flag changes. |
| 87       | `sub rax, r10`                  | It subtracts the number in `r10` from `rax` (8 bytes). The difference stays in `rax`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 88       | `xor edx, edx`                  | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 89       | `mov r10d, Lump_size`           | It puts the number `Lump_size` (the bytes of one whole `Lump`) into `r10d`. The old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 90       | `div r10`                       | It divides the number in `rdx` and `rax` together by the number in `r10`. The quotient goes into `rax`, and what is left over goes into `rdx`. The flags mean nothing afterwards. |
| 91       | `mov edx, eax`                  | It copies the number in `eax` into `edx`. `eax` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 92       | `lea rcx, [Form_Map]`           | It works out the address of `Form_Map` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 93       | `call printf`                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 94       | `lea rcx, [File_Map]`           | It works out the address of `File_Map` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 95       | `call Add_Wad`                  | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 96       | `lea rcx, [Form_Count]`         | It works out the address of `Form_Count` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 97       | `mov edx, [Lump_Count]`         | It goes to the memory at the place that is called `Lump_Count`, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 98       | `call printf`                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 99       | `mov rcx, [Map_Name]`           | It goes to the memory at the place that is called `Map_Name`, reads 8 bytes and copies them into `rcx`. The memory keeps its number. The old number in `rcx` is gone. No flag changes. |
| 100      | `call Find_Lump`                | It calls the function `Find_Lump`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Find_Lump`. When `Find_Lump` is done, its `ret` comes back to the next line. What `Find_Lump` does: Finds a lump by its name. |
| 101      | `test rax, rax`                 | It looks at `rax` without changing it. ZF becomes 1 if `rax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 102      | `jz .main_Pop_Registers`        | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Pop_Registers`. If no, it simply goes on with the next line. |
| 103      | `lea r10, [Lumps]`              | It works out the address of `Lumps` and puts this address into `r10`. It only calculates: it does not read the memory. No flag changes. |
| 104      | `sub rax, r10`                  | It subtracts the number in `r10` from `rax` (8 bytes). The difference stays in `rax`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 105      | `xor edx, edx`                  | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 106      | `mov r10d, Lump_size`           | It puts the number `Lump_size` (the bytes of one whole `Lump`) into `r10d`. The old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 107      | `div r10`                       | It divides the number in `rdx` and `rax` together by the number in `r10`. The quotient goes into `rax`, and what is left over goes into `rdx`. The flags mean nothing afterwards. |
| 108      | `mov edx, eax`                  | It copies the number in `eax` into `edx`. `eax` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 109      | `lea rcx, [Form_Map]`           | It works out the address of `Form_Map` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 110      | `call printf`                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 111      | `.main_Pop_Registers:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 112      | `xor eax, eax`                  | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 113      | `add rsp, 40`                   | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 114      | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `all` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK077
PS> ..\engine\build.ps1 all
Built: all.exe
PS> gdb -q .\all.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6054e1450 in main ()
(gdb) x/i $rip
=> 0x7ff6054e1450 <main>:    sub    rsp,0x28
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 77 all
```

#### Step 1 of 55, line 59: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6054e1450 <main>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff6058735d0     140694631429584        r8  0x65eaf0           6679280              * rip    0x7ff6054e1454     <main+4>
  rbx 0x7ff605873490     140694631429264        r9  0x64f4b8           6616248                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xbb1c8feca681     205731348129409        cs     0x33               51
  rdx 0x64e360           6611808                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff605873490
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 40 = 6291040 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe60`. `rip` was `0x7ff6054e1450` and is now `0x7ff6054e1454`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 55, line 60: `lea rcx, [File_Base]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff6054e1454 <main+4>:    lea    rcx,[rip+0x119ba5]        # 0x7ff6055fb000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6058735d0     140694631429584        r8  0x65eaf0           6679280              * rip    0x7ff6054e145b     <main+11>
  rbx 0x7ff605873490     140694631429264        r9  0x64f4b8           6616248                eflags 0x206              [ PF IF ]
* rcx 0x7ff6055fb000     140694628839424        r10 0xbb1c8feca681     205731348129409        cs     0x33               51
  rdx 0x64e360           6611808                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff605873490
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6055fb000` goes into `rcx`. This is the address of `File_Base`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff6055fb000`. `rip` was `0x7ff6054e1454` and is now `0x7ff6054e145b`. The instruction is 7 bytes long (`48 8d 0d a5 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 55, line 61: `call Add_Wad`

*colors, things and sounds*

```text
(gdb) x/i $rip
=> 0x7ff6054e145b <main+11>:    call   0x7ff6054e4a8c <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e1460     <main+16>
  rbx 0x7ff605873490     140694631429264      * r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0x4218461          69305441             * r10 0x0                0                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff605873490
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6058735d0` and is now `0x1`. `rcx` was `0x7ff6055fb000` and is now `0x4218461`. `rdx` was `0x64e360` and is now `0x10000`. `r8` was `0x65eaf0` and is now `0x7ffffffffffffffc`. `r9` was `0x64f4b8` and is now `0x0`. `r10` was `0xbb1c8feca681` and is now `0x0`. `r11` was `0x5ffe88` and is now `0x0`. `rip` was `0x7ff6054e145b` and is now `0x7ff6054e1460`. The instruction is 5 bytes long (`e8 2c 36 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 4 of 55, line 62: `lea rcx, [Form_Count]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6054e1460 <main+16>:    lea    rcx,[rip+0x119bd1]        # 0x7ff6055fb038 <Form_Count>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e1467     <main+23>
  rbx 0x7ff605873490     140694631429264        r9  0x0                0                      eflags 0x202              [ IF ]
* rcx 0x7ff6055fb038     140694628839480        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff605873490
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6055fb038` goes into `rcx`. This is the address of `Form_Count`.
- **Registers:**  `rcx` was `0x4218461` and is now `0x7ff6055fb038`. `rip` was `0x7ff6054e1460` and is now `0x7ff6054e1467`. The instruction is 7 bytes long (`48 8d 0d d1 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 55, line 63: `mov edx, [Lump_Count]`

*load the number of lumps*

```text
(gdb) x/i $rip
=> 0x7ff6054e1467 <main+23>:    mov    edx,DWORD PTR [rip+0x384f2b]        # 0x7ff605866398 <Lump_Count>
(gdb) x/4xb 0x7ff605866398
0x7ff605866398 <Lump_Count>:    0x1a    0x0e    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e146d     <main+29>
  rbx 0x7ff605873490     140694631429264        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ff6055fb038     140694628839480        r10 0x0                0                      cs     0x33               51
* rdx 0xe1a              3610                   r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff605873490
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff605866398
0x7ff605866398 <Lump_Count>:    0x1a    0x0e    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff605866398`. It copies 4 bytes from the memory at `[Lump_Count]` into `edx`. The number is 3610 (in hex `0xe1a`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[Lump_Count]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0xe1a`. `rip` was `0x7ff6054e1467` and is now `0x7ff6054e146d`. The instruction is 6 bytes long (`8b 15 2b 4f 38 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff605866398`: `1a 0e 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 3610 (in hex `0xe1a`).

#### Step 6 of 55, line 64: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6054e146d <main+29>:    call   0x7ff6055f9c10 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e1472     <main+34>
  rbx 0x7ff605873490     140694631429264      * r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7c           6290044                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000e1a
0x5ffe70:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 19 (in hex `0x13`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x13`. `rcx` was `0x7ff6055fb038` and is now `0x5ffdb0`. `rdx` was `0xe1a` and is now `0x10000`. `r9` was `0x0` and is now `0x2042`. `r10` was `0x0` and is now `0x5ffa7c`. `r11` was `0x0` and is now `0x5ffcb0`. `rip` was `0x7ff6054e146d` and is now `0x7ff6054e1472`. The instruction is 5 bytes long (`e8 9e 87 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 7 of 55, line 65: `mov rcx, [Map_Name]`

*load the name of the map*

```text
(gdb) x/i $rip
=> 0x7ff6054e1472 <main+34>:    mov    rcx,QWORD PTR [rip+0x119be7]        # 0x7ff6055fb060 <Map_Name>
(gdb) x/8xb 0x7ff6055fb060
0x7ff6055fb060 <Map_Name>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e1479     <main+41>
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x313050414d       211263963469           r10 0x5ffa7c           6290044                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000e1a
0x5ffe70:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/8xb 0x7ff6055fb060
0x7ff6055fb060 <Map_Name>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6055fb060`. That is the place that we call `Map_Name`. It copies 8 bytes from the memory at `[Map_Name]` into `rcx`. The number is `0x313050414d`. Before, `rcx` held `0x5ffdb0`. That old number is gone now. The memory at `[Map_Name]` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x313050414d`. `rip` was `0x7ff6054e1472` and is now `0x7ff6054e1479`. The instruction is 7 bytes long (`48 8b 0d e7 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6055fb060` (`Map_Name`): `4d 41 50 30 31 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x313050414d`.

#### Step 8 of 55, line 66: `call Find_Lump`

*where is it now?*

```text
(gdb) x/i $rip
=> 0x7ff6054e1479 <main+41>:    call   0x7ff6054e4b74 <Find_Lump>
(gdb) nexti
(gdb) info registers
* rax 0x7ff605806398     140694630982552        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e147e     <main+46>
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x313050414d       211263963469         * r10 0xe1a              3610                   cs     0x33               51
  rdx 0x10000            65536                * r11 0x7ff605806398     140694630982552        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000e1a
0x5ffe70:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It calls a function that we did not write: `Find_Lump`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x7ff605806398`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x13` and is now `0x7ff605806398`. `r10` was `0x5ffa7c` and is now `0xe1a`. `r11` was `0x5ffcb0` and is now `0x7ff605806398`. `rip` was `0x7ff6054e1479` and is now `0x7ff6054e147e`. The instruction is 5 bytes long (`e8 f6 36 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 55, line 67: `test rax, rax`

*is it there?*

```text
(gdb) x/i $rip
=> 0x7ff6054e147e <main+46>:    test   rax,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff605806398     140694630982552        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e1481     <main+49>
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x313050414d       211263963469           r10 0xe1a              3610                   cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff605806398     140694630982552        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000e1a
0x5ffe70:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `test` looks at `rax`, which holds `0x7ff605806398`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6054e147e` and is now `0x7ff6054e1481`. The instruction is 3 bytes long (`48 85 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 55, line 68: `jz .main_Pop_Registers`

*branch if not*

```text
(gdb) x/i $rip
=> 0x7ff6054e1481 <main+49>:    je     0x7ff6054e154e <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff605806398     140694630982552        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e1487     <main+55>
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x313050414d       211263963469           r10 0xe1a              3610                   cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff605806398     140694630982552        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000e1a
0x5ffe70:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6054e1481` and is now `0x7ff6054e1487`. The instruction is 6 bytes long (`0f 84 c7 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 55, line 69: `lea r10, [Lumps]`

*load address of the table*

```text
(gdb) x/i $rip
=> 0x7ff6054e1487 <main+55>:    lea    r10,[rip+0x324f0a]        # 0x7ff605806398 <Lumps>
(gdb) stepi
(gdb) info registers
  rax 0x7ff605806398     140694630982552        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e148e     <main+62>
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x313050414d       211263963469         * r10 0x7ff605806398     140694630982552        cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff605806398     140694630982552        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000e1a
0x5ffe70:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff605806398` goes into `r10`.
- **Registers:**  `r10` was `0xe1a` and is now `0x7ff605806398`. `rip` was `0x7ff6054e1487` and is now `0x7ff6054e148e`. The instruction is 7 bytes long (`4c 8d 15 0a 4f 32 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 55, line 70: `sub rax, r10`

*bytes before the entry*

```text
(gdb) x/i $rip
=> 0x7ff6054e148e <main+62>:    sub    rax,r10
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e1491     <main+65>
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x313050414d       211263963469           r10 0x7ff605806398     140694630982552        cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff605806398     140694630982552        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000e1a
0x5ffe70:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `rax` held `0x7ff605806398`. `r10` holds `0x7ff605806398`. The processor calculates 0x7ff605806398 − 0x7ff605806398 = 0 and puts the result into `rax`.
- **Registers:**  `rax` was `0x7ff605806398` and is now `0x0`. `rip` was `0x7ff6054e148e` and is now `0x7ff6054e1491`. The instruction is 3 bytes long (`4c 29 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 55, line 71: `xor edx, edx`

*div needs edx*

```text
(gdb) x/i $rip
=> 0x7ff6054e1491 <main+65>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e1493     <main+67>
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x313050414d       211263963469           r10 0x7ff605806398     140694630982552        cs     0x33               51
* rdx 0x0                0                      r11 0x7ff605806398     140694630982552        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000e1a
0x5ffe70:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held 65536 (in hex `0x10000`).
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff6054e1491` and is now `0x7ff6054e1493`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 55, line 72: `mov r10d, Lump_size`

*load the size of an entry*

```text
(gdb) x/i $rip
=> 0x7ff6054e1493 <main+67>:    mov    r10d,0x18
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e1499     <main+73>
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x313050414d       211263963469         * r10 0x18               24                     cs     0x33               51
  rdx 0x0                0                      r11 0x7ff605806398     140694630982552        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000e1a
0x5ffe70:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It puts the number 24 (in hex `0x18`) into `r10d`. That fills 4 bytes. Before, `r10d` held `0x5806398`. That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x7ff605806398` and is now `0x18`. `rip` was `0x7ff6054e1493` and is now `0x7ff6054e1499`. The instruction is 6 bytes long (`41 ba 18 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 55, line 73: `div r10`

*now it is the number of the entry*

```text
(gdb) x/i $rip
=> 0x7ff6054e1499 <main+73>:    div    r10
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e149c     <main+76>
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x313050414d       211263963469           r10 0x18               24                     cs     0x33               51
  rdx 0x0                0                      r11 0x7ff605806398     140694630982552        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000e1a
0x5ffe70:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** The number to divide stands in `rdx` and `rax` together. That is 0. It is divided by `r10`, which is 24. Division gives two results: 0 : 24 = 0, remainder 0. The result goes into `rax` and the remainder into `rdx`.
- **Registers:**  `rip` was `0x7ff6054e1499` and is now `0x7ff6054e149c`. The instruction is 3 bytes long (`49 f7 f2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 55, line 74: `mov edx, eax`

*load it*

```text
(gdb) x/i $rip
=> 0x7ff6054e149c <main+76>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e149e     <main+78>
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x313050414d       211263963469           r10 0x18               24                     cs     0x33               51
  rdx 0x0                0                      r11 0x7ff605806398     140694630982552        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000e1a
0x5ffe70:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff6054e149c` and is now `0x7ff6054e149e`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 55, line 75: `lea rcx, [Form_Map]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6054e149e <main+78>:    lea    rcx,[rip+0x119ba5]        # 0x7ff6055fb04a <Form_Map>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e14a5     <main+85>
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff6055fb04a     140694628839498        r10 0x18               24                     cs     0x33               51
  rdx 0x0                0                      r11 0x7ff605806398     140694630982552        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000e1a
0x5ffe70:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6055fb04a` goes into `rcx`. This is the address of `Form_Map`.
- **Registers:**  `rcx` was `0x313050414d` and is now `0x7ff6055fb04a`. `rip` was `0x7ff6054e149e` and is now `0x7ff6054e14a5`. The instruction is 7 bytes long (`48 8d 0d a5 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 55, line 76: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6054e14a5 <main+85>:    call   0x7ff6055f9c10 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x11               17                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e14aa     <main+90>
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 17 (in hex `0x11`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x11`. `rcx` was `0x7ff6055fb04a` and is now `0x5ffdb0`. `rdx` was `0x0` and is now `0x10000`. `r10` was `0x18` and is now `0x5ffa7f`. `r11` was `0x7ff605806398` and is now `0x5ffcb0`. `rip` was `0x7ff6054e14a5` and is now `0x7ff6054e14aa`. The instruction is 5 bytes long (`e8 66 87 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 19 of 55, line 77: `lea rcx, [File_Pictures]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff6054e14aa <main+90>:    lea    rcx,[rip+0x119b65]        # 0x7ff6055fb016 <File_Pictures>
(gdb) stepi
(gdb) info registers
  rax 0x11               17                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e14b1     <main+97>
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff6055fb016     140694628839446        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6055fb016` goes into `rcx`. This is the address of `File_Pictures`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff6055fb016`. `rip` was `0x7ff6054e14aa` and is now `0x7ff6054e14b1`. The instruction is 7 bytes long (`48 8d 0d 65 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 55, line 78: `call Add_Wad`

*pictures for walls and floors*

```text
(gdb) x/i $rip
=> 0x7ff6054e14b1 <main+97>:    call   0x7ff6054e4a8c <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e14b6     <main+102>
  rbx 0x7ff605873490     140694631429264      * r9  0x0                0                      eflags 0x202              [ IF ]
* rcx 0x8665914          140925204            * r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x11` and is now `0x1`. `rcx` was `0x7ff6055fb016` and is now `0x8665914`. `r9` was `0x2042` and is now `0x0`. `r10` was `0x5ffa7f` and is now `0x0`. `r11` was `0x5ffcb0` and is now `0x0`. `rip` was `0x7ff6054e14b1` and is now `0x7ff6054e14b6`. The instruction is 5 bytes long (`e8 d6 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 21 of 55, line 79: `lea rcx, [Form_Count]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6054e14b6 <main+102>:    lea    rcx,[rip+0x119b7b]        # 0x7ff6055fb038 <Form_Count>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e14bd     <main+109>
  rbx 0x7ff605873490     140694631429264        r9  0x0                0                      eflags 0x202              [ IF ]
* rcx 0x7ff6055fb038     140694628839480        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6055fb038` goes into `rcx`. This is the address of `Form_Count`.
- **Registers:**  `rcx` was `0x8665914` and is now `0x7ff6055fb038`. `rip` was `0x7ff6054e14b6` and is now `0x7ff6054e14bd`. The instruction is 7 bytes long (`48 8d 0d 7b 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 55, line 80: `mov edx, [Lump_Count]`

*load the number of lumps*

```text
(gdb) x/i $rip
=> 0x7ff6054e14bd <main+109>:    mov    edx,DWORD PTR [rip+0x384ed5]        # 0x7ff605866398 <Lump_Count>
(gdb) x/4xb 0x7ff605866398
0x7ff605866398 <Lump_Count>:    0x0a    0x23    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e14c3     <main+115>
  rbx 0x7ff605873490     140694631429264        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ff6055fb038     140694628839480        r10 0x0                0                      cs     0x33               51
* rdx 0x230a             8970                   r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff605866398
0x7ff605866398 <Lump_Count>:    0x0a    0x23    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff605866398`. It copies 4 bytes from the memory at `[Lump_Count]` into `edx`. The number is 8970 (in hex `0x230a`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[Lump_Count]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x230a`. `rip` was `0x7ff6054e14bd` and is now `0x7ff6054e14c3`. The instruction is 6 bytes long (`8b 15 d5 4e 38 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff605866398`: `0a 23 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 8970 (in hex `0x230a`).

#### Step 23 of 55, line 81: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6054e14c3 <main+115>:    call   0x7ff6055f9c10 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e14c8     <main+120>
  rbx 0x7ff605873490     140694631429264      * r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7c           6290044                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000230a
0x5ffe70:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 19 (in hex `0x13`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x13`. `rcx` was `0x7ff6055fb038` and is now `0x5ffdb0`. `rdx` was `0x230a` and is now `0x10000`. `r9` was `0x0` and is now `0x2042`. `r10` was `0x0` and is now `0x5ffa7c`. `r11` was `0x0` and is now `0x5ffcb0`. `rip` was `0x7ff6054e14c3` and is now `0x7ff6054e14c8`. The instruction is 5 bytes long (`e8 48 87 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 24 of 55, line 82: `mov rcx, [Map_Name]`

*load the name of the map*

```text
(gdb) x/i $rip
=> 0x7ff6054e14c8 <main+120>:    mov    rcx,QWORD PTR [rip+0x119b91]        # 0x7ff6055fb060 <Map_Name>
(gdb) x/8xb 0x7ff6055fb060
0x7ff6055fb060 <Map_Name>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e14cf     <main+127>
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x313050414d       211263963469           r10 0x5ffa7c           6290044                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000230a
0x5ffe70:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/8xb 0x7ff6055fb060
0x7ff6055fb060 <Map_Name>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6055fb060`. That is the place that we call `Map_Name`. It copies 8 bytes from the memory at `[Map_Name]` into `rcx`. The number is `0x313050414d`. Before, `rcx` held `0x5ffdb0`. That old number is gone now. The memory at `[Map_Name]` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x313050414d`. `rip` was `0x7ff6054e14c8` and is now `0x7ff6054e14cf`. The instruction is 7 bytes long (`48 8b 0d 91 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6055fb060` (`Map_Name`): `4d 41 50 30 31 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x313050414d`.

#### Step 25 of 55, line 83: `call Find_Lump`

*where is it now?*

```text
(gdb) x/i $rip
=> 0x7ff6054e14cf <main+127>:    call   0x7ff6054e4b74 <Find_Lump>
(gdb) nexti
(gdb) info registers
* rax 0x7ff605806398     140694630982552        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e14d4     <main+132>
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x313050414d       211263963469         * r10 0x230a             8970                   cs     0x33               51
  rdx 0x10000            65536                * r11 0x7ff605806398     140694630982552        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000230a
0x5ffe70:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It calls a function that we did not write: `Find_Lump`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x7ff605806398`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x13` and is now `0x7ff605806398`. `r10` was `0x5ffa7c` and is now `0x230a`. `r11` was `0x5ffcb0` and is now `0x7ff605806398`. `rip` was `0x7ff6054e14cf` and is now `0x7ff6054e14d4`. The instruction is 5 bytes long (`e8 a0 36 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 26 of 55, line 84: `test rax, rax`

*is it there?*

```text
(gdb) x/i $rip
=> 0x7ff6054e14d4 <main+132>:    test   rax,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff605806398     140694630982552        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e14d7     <main+135>
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x313050414d       211263963469           r10 0x230a             8970                   cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff605806398     140694630982552        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000230a
0x5ffe70:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `test` looks at `rax`, which holds `0x7ff605806398`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6054e14d4` and is now `0x7ff6054e14d7`. The instruction is 3 bytes long (`48 85 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 55, line 85: `jz .main_Pop_Registers`

*branch if not*

```text
(gdb) x/i $rip
=> 0x7ff6054e14d7 <main+135>:    je     0x7ff6054e154e <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff605806398     140694630982552        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e14d9     <main+137>
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x313050414d       211263963469           r10 0x230a             8970                   cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff605806398     140694630982552        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000230a
0x5ffe70:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6054e14d7` and is now `0x7ff6054e14d9`. The instruction is 2 bytes long (`74 75`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 55, line 86: `lea r10, [Lumps]`

*load address of the table*

```text
(gdb) x/i $rip
=> 0x7ff6054e14d9 <main+137>:    lea    r10,[rip+0x324eb8]        # 0x7ff605806398 <Lumps>
(gdb) stepi
(gdb) info registers
  rax 0x7ff605806398     140694630982552        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e14e0     <main+144>
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x313050414d       211263963469         * r10 0x7ff605806398     140694630982552        cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff605806398     140694630982552        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000230a
0x5ffe70:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff605806398` goes into `r10`.
- **Registers:**  `r10` was `0x230a` and is now `0x7ff605806398`. `rip` was `0x7ff6054e14d9` and is now `0x7ff6054e14e0`. The instruction is 7 bytes long (`4c 8d 15 b8 4e 32 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 55, line 87: `sub rax, r10`

*bytes before the entry*

```text
(gdb) x/i $rip
=> 0x7ff6054e14e0 <main+144>:    sub    rax,r10
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e14e3     <main+147>
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x313050414d       211263963469           r10 0x7ff605806398     140694630982552        cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff605806398     140694630982552        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000230a
0x5ffe70:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `rax` held `0x7ff605806398`. `r10` holds `0x7ff605806398`. The processor calculates 0x7ff605806398 − 0x7ff605806398 = 0 and puts the result into `rax`.
- **Registers:**  `rax` was `0x7ff605806398` and is now `0x0`. `rip` was `0x7ff6054e14e0` and is now `0x7ff6054e14e3`. The instruction is 3 bytes long (`4c 29 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 55, line 88: `xor edx, edx`

*div needs edx*

```text
(gdb) x/i $rip
=> 0x7ff6054e14e3 <main+147>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e14e5     <main+149>
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x313050414d       211263963469           r10 0x7ff605806398     140694630982552        cs     0x33               51
* rdx 0x0                0                      r11 0x7ff605806398     140694630982552        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000230a
0x5ffe70:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held 65536 (in hex `0x10000`).
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff6054e14e3` and is now `0x7ff6054e14e5`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 55, line 89: `mov r10d, Lump_size`

*load the size of an entry*

```text
(gdb) x/i $rip
=> 0x7ff6054e14e5 <main+149>:    mov    r10d,0x18
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e14eb     <main+155>
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x313050414d       211263963469         * r10 0x18               24                     cs     0x33               51
  rdx 0x0                0                      r11 0x7ff605806398     140694630982552        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000230a
0x5ffe70:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It puts the number 24 (in hex `0x18`) into `r10d`. That fills 4 bytes. Before, `r10d` held `0x5806398`. That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x7ff605806398` and is now `0x18`. `rip` was `0x7ff6054e14e5` and is now `0x7ff6054e14eb`. The instruction is 6 bytes long (`41 ba 18 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 55, line 90: `div r10`

*now it is the number of the entry*

```text
(gdb) x/i $rip
=> 0x7ff6054e14eb <main+155>:    div    r10
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e14ee     <main+158>
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x313050414d       211263963469           r10 0x18               24                     cs     0x33               51
  rdx 0x0                0                      r11 0x7ff605806398     140694630982552        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000230a
0x5ffe70:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** The number to divide stands in `rdx` and `rax` together. That is 0. It is divided by `r10`, which is 24. Division gives two results: 0 : 24 = 0, remainder 0. The result goes into `rax` and the remainder into `rdx`.
- **Registers:**  `rip` was `0x7ff6054e14eb` and is now `0x7ff6054e14ee`. The instruction is 3 bytes long (`49 f7 f2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 55, line 91: `mov edx, eax`

*load it*

```text
(gdb) x/i $rip
=> 0x7ff6054e14ee <main+158>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e14f0     <main+160>
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x313050414d       211263963469           r10 0x18               24                     cs     0x33               51
  rdx 0x0                0                      r11 0x7ff605806398     140694630982552        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000230a
0x5ffe70:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff6054e14ee` and is now `0x7ff6054e14f0`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 55, line 92: `lea rcx, [Form_Map]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6054e14f0 <main+160>:    lea    rcx,[rip+0x119b53]        # 0x7ff6055fb04a <Form_Map>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e14f7     <main+167>
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff6055fb04a     140694628839498        r10 0x18               24                     cs     0x33               51
  rdx 0x0                0                      r11 0x7ff605806398     140694630982552        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000230a
0x5ffe70:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6055fb04a` goes into `rcx`. This is the address of `Form_Map`.
- **Registers:**  `rcx` was `0x313050414d` and is now `0x7ff6055fb04a`. `rip` was `0x7ff6054e14f0` and is now `0x7ff6054e14f7`. The instruction is 7 bytes long (`48 8d 0d 53 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 55, line 93: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6054e14f7 <main+167>:    call   0x7ff6055f9c10 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x11               17                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e14fc     <main+172>
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 17 (in hex `0x11`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x11`. `rcx` was `0x7ff6055fb04a` and is now `0x5ffdb0`. `rdx` was `0x0` and is now `0x10000`. `r10` was `0x18` and is now `0x5ffa7f`. `r11` was `0x7ff605806398` and is now `0x5ffcb0`. `rip` was `0x7ff6054e14f7` and is now `0x7ff6054e14fc`. The instruction is 5 bytes long (`e8 14 87 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 36 of 55, line 94: `lea rcx, [File_Map]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff6054e14fc <main+172>:    lea    rcx,[rip+0x119b24]        # 0x7ff6055fb027 <File_Map>
(gdb) stepi
(gdb) info registers
  rax 0x11               17                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e1503     <main+179>
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff6055fb027     140694628839463        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6055fb027` goes into `rcx`. This is the address of `File_Map`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff6055fb027`. `rip` was `0x7ff6054e14fc` and is now `0x7ff6054e1503`. The instruction is 7 bytes long (`48 8d 0d 24 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 55, line 95: `call Add_Wad`

*the map*

```text
(gdb) x/i $rip
=> 0x7ff6054e1503 <main+179>:    call   0x7ff6054e4a8c <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e1508     <main+184>
  rbx 0x7ff605873490     140694631429264      * r9  0x0                0                      eflags 0x202              [ IF ]
* rcx 0x663928           6699304              * r10 0x5000000000000000 5764607523034234880    cs     0x33               51
  rdx 0x10000            65536                * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x11` and is now `0x1`. `rcx` was `0x7ff6055fb027` and is now `0x663928`. `r9` was `0x2042` and is now `0x0`. `r10` was `0x5ffa7f` and is now `0x5000000000000000`. `r11` was `0x5ffcb0` and is now `0x0`. `rip` was `0x7ff6054e1503` and is now `0x7ff6054e1508`. The instruction is 5 bytes long (`e8 84 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 38 of 55, line 96: `lea rcx, [Form_Count]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6054e1508 <main+184>:    lea    rcx,[rip+0x119b29]        # 0x7ff6055fb038 <Form_Count>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e150f     <main+191>
  rbx 0x7ff605873490     140694631429264        r9  0x0                0                      eflags 0x202              [ IF ]
* rcx 0x7ff6055fb038     140694628839480        r10 0x5000000000000000 5764607523034234880    cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6055fb038` goes into `rcx`. This is the address of `Form_Count`.
- **Registers:**  `rcx` was `0x663928` and is now `0x7ff6055fb038`. `rip` was `0x7ff6054e1508` and is now `0x7ff6054e150f`. The instruction is 7 bytes long (`48 8d 0d 29 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 55, line 97: `mov edx, [Lump_Count]`

*load the number of lumps*

```text
(gdb) x/i $rip
=> 0x7ff6054e150f <main+191>:    mov    edx,DWORD PTR [rip+0x384e83]        # 0x7ff605866398 <Lump_Count>
(gdb) x/4xb 0x7ff605866398
0x7ff605866398 <Lump_Count>:    0x15    0x23    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e1515     <main+197>
  rbx 0x7ff605873490     140694631429264        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ff6055fb038     140694628839480        r10 0x5000000000000000 5764607523034234880    cs     0x33               51
* rdx 0x2315             8981                   r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff605866398
0x7ff605866398 <Lump_Count>:    0x15    0x23    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff605866398`. It copies 4 bytes from the memory at `[Lump_Count]` into `edx`. The number is 8981 (in hex `0x2315`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[Lump_Count]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x2315`. `rip` was `0x7ff6054e150f` and is now `0x7ff6054e1515`. The instruction is 6 bytes long (`8b 15 83 4e 38 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff605866398`: `15 23 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 8981 (in hex `0x2315`).

#### Step 40 of 55, line 98: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6054e1515 <main+197>:    call   0x7ff6055f9c10 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e151a     <main+202>
  rbx 0x7ff605873490     140694631429264      * r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7c           6290044                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000002315
0x5ffe70:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 19 (in hex `0x13`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x13`. `rcx` was `0x7ff6055fb038` and is now `0x5ffdb0`. `rdx` was `0x2315` and is now `0x10000`. `r9` was `0x0` and is now `0x2042`. `r10` was `0x5000000000000000` and is now `0x5ffa7c`. `r11` was `0x0` and is now `0x5ffcb0`. `rip` was `0x7ff6054e1515` and is now `0x7ff6054e151a`. The instruction is 5 bytes long (`e8 f6 86 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 41 of 55, line 99: `mov rcx, [Map_Name]`

*load the name of the map*

```text
(gdb) x/i $rip
=> 0x7ff6054e151a <main+202>:    mov    rcx,QWORD PTR [rip+0x119b3f]        # 0x7ff6055fb060 <Map_Name>
(gdb) x/8xb 0x7ff6055fb060
0x7ff6055fb060 <Map_Name>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e1521     <main+209>
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x313050414d       211263963469           r10 0x5ffa7c           6290044                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000002315
0x5ffe70:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/8xb 0x7ff6055fb060
0x7ff6055fb060 <Map_Name>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6055fb060`. That is the place that we call `Map_Name`. It copies 8 bytes from the memory at `[Map_Name]` into `rcx`. The number is `0x313050414d`. Before, `rcx` held `0x5ffdb0`. That old number is gone now. The memory at `[Map_Name]` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x313050414d`. `rip` was `0x7ff6054e151a` and is now `0x7ff6054e1521`. The instruction is 7 bytes long (`48 8b 0d 3f 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6055fb060` (`Map_Name`): `4d 41 50 30 31 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x313050414d`.

#### Step 42 of 55, line 100: `call Find_Lump`

*where is it now?*

```text
(gdb) x/i $rip
=> 0x7ff6054e1521 <main+209>:    call   0x7ff6054e4b74 <Find_Lump>
(gdb) nexti
(gdb) info registers
* rax 0x7ff60583ac88     140694631197832        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e1526     <main+214>
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x313050414d       211263963469         * r10 0x2315             8981                   cs     0x33               51
  rdx 0x10000            65536                * r11 0x7ff605806398     140694630982552        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000002315
0x5ffe70:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It calls a function that we did not write: `Find_Lump`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x7ff60583ac88`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x13` and is now `0x7ff60583ac88`. `r10` was `0x5ffa7c` and is now `0x2315`. `r11` was `0x5ffcb0` and is now `0x7ff605806398`. `rip` was `0x7ff6054e1521` and is now `0x7ff6054e1526`. The instruction is 5 bytes long (`e8 4e 36 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 43 of 55, line 101: `test rax, rax`

*is it there?*

```text
(gdb) x/i $rip
=> 0x7ff6054e1526 <main+214>:    test   rax,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff60583ac88     140694631197832        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e1529     <main+217>
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x313050414d       211263963469           r10 0x2315             8981                   cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff605806398     140694630982552        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000002315
0x5ffe70:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `test` looks at `rax`, which holds `0x7ff60583ac88`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6054e1526` and is now `0x7ff6054e1529`. The instruction is 3 bytes long (`48 85 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 55, line 102: `jz .main_Pop_Registers`

*branch if not*

```text
(gdb) x/i $rip
=> 0x7ff6054e1529 <main+217>:    je     0x7ff6054e154e <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff60583ac88     140694631197832        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e152b     <main+219>
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x313050414d       211263963469           r10 0x2315             8981                   cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff605806398     140694630982552        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000002315
0x5ffe70:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6054e1529` and is now `0x7ff6054e152b`. The instruction is 2 bytes long (`74 23`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 55, line 103: `lea r10, [Lumps]`

*load address of the table*

```text
(gdb) x/i $rip
=> 0x7ff6054e152b <main+219>:    lea    r10,[rip+0x324e66]        # 0x7ff605806398 <Lumps>
(gdb) stepi
(gdb) info registers
  rax 0x7ff60583ac88     140694631197832        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e1532     <main+226>
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x313050414d       211263963469         * r10 0x7ff605806398     140694630982552        cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff605806398     140694630982552        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000002315
0x5ffe70:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff605806398` goes into `r10`.
- **Registers:**  `r10` was `0x2315` and is now `0x7ff605806398`. `rip` was `0x7ff6054e152b` and is now `0x7ff6054e1532`. The instruction is 7 bytes long (`4c 8d 15 66 4e 32 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 55, line 104: `sub rax, r10`

*bytes before the entry*

```text
(gdb) x/i $rip
=> 0x7ff6054e1532 <main+226>:    sub    rax,r10
(gdb) stepi
(gdb) info registers
* rax 0x348f0            215280                 r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e1535     <main+229>
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x313050414d       211263963469           r10 0x7ff605806398     140694630982552        cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff605806398     140694630982552        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000002315
0x5ffe70:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `rax` held `0x7ff60583ac88`. `r10` holds `0x7ff605806398`. The processor calculates 0x7ff60583ac88 − 0x7ff605806398 = 215280 and puts the result into `rax`.
- **Registers:**  `rax` was `0x7ff60583ac88` and is now `0x348f0`. `rip` was `0x7ff6054e1532` and is now `0x7ff6054e1535`. The instruction is 3 bytes long (`4c 29 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 55, line 105: `xor edx, edx`

*div needs edx*

```text
(gdb) x/i $rip
=> 0x7ff6054e1535 <main+229>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x348f0            215280                 r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e1537     <main+231>
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x313050414d       211263963469           r10 0x7ff605806398     140694630982552        cs     0x33               51
* rdx 0x0                0                      r11 0x7ff605806398     140694630982552        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000002315
0x5ffe70:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held 65536 (in hex `0x10000`).
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff6054e1535` and is now `0x7ff6054e1537`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 55, line 106: `mov r10d, Lump_size`

*load the size of an entry*

```text
(gdb) x/i $rip
=> 0x7ff6054e1537 <main+231>:    mov    r10d,0x18
(gdb) stepi
(gdb) info registers
  rax 0x348f0            215280                 r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e153d     <main+237>
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x313050414d       211263963469         * r10 0x18               24                     cs     0x33               51
  rdx 0x0                0                      r11 0x7ff605806398     140694630982552        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000002315
0x5ffe70:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It puts the number 24 (in hex `0x18`) into `r10d`. That fills 4 bytes. Before, `r10d` held `0x5806398`. That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x7ff605806398` and is now `0x18`. `rip` was `0x7ff6054e1537` and is now `0x7ff6054e153d`. The instruction is 6 bytes long (`41 ba 18 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 55, line 107: `div r10`

*now it is the number of the entry*

```text
(gdb) x/i $rip
=> 0x7ff6054e153d <main+237>:    div    r10
(gdb) stepi
(gdb) info registers
* rax 0x230a             8970                   r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e1540     <main+240>
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x313050414d       211263963469           r10 0x18               24                     cs     0x33               51
  rdx 0x0                0                      r11 0x7ff605806398     140694630982552        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000002315
0x5ffe70:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** The number to divide stands in `rdx` and `rax` together. That is 215280. It is divided by `r10`, which is 24. Division gives two results: 215280 : 24 = 8970, remainder 0. The result goes into `rax` and the remainder into `rdx`.
- **Registers:**  `rax` was `0x348f0` and is now `0x230a`. `rip` was `0x7ff6054e153d` and is now `0x7ff6054e1540`. The instruction is 3 bytes long (`49 f7 f2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 55, line 108: `mov edx, eax`

*load it*

```text
(gdb) x/i $rip
=> 0x7ff6054e1540 <main+240>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x230a             8970                   r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e1542     <main+242>
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x313050414d       211263963469           r10 0x18               24                     cs     0x33               51
* rdx 0x230a             8970                   r11 0x7ff605806398     140694630982552        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000002315
0x5ffe70:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is 8970 (in hex `0x230a`). Before, `edx` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x230a`. `rip` was `0x7ff6054e1540` and is now `0x7ff6054e1542`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 55, line 109: `lea rcx, [Form_Map]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6054e1542 <main+242>:    lea    rcx,[rip+0x119b01]        # 0x7ff6055fb04a <Form_Map>
(gdb) stepi
(gdb) info registers
  rax 0x230a             8970                   r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e1549     <main+249>
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff6055fb04a     140694628839498        r10 0x18               24                     cs     0x33               51
  rdx 0x230a             8970                   r11 0x7ff605806398     140694630982552        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000002315
0x5ffe70:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6055fb04a` goes into `rcx`. This is the address of `Form_Map`.
- **Registers:**  `rcx` was `0x313050414d` and is now `0x7ff6055fb04a`. `rip` was `0x7ff6054e1542` and is now `0x7ff6054e1549`. The instruction is 7 bytes long (`48 8d 0d 01 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 55, line 110: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6054e1549 <main+249>:    call   0x7ff6055f9c10 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e154e     <main.main_Pop_Regi…
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7c           6290044                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000230a
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 20 (in hex `0x14`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x230a` and is now `0x14`. `rcx` was `0x7ff6055fb04a` and is now `0x5ffdb0`. `rdx` was `0x230a` and is now `0x10000`. `r10` was `0x18` and is now `0x5ffa7c`. `r11` was `0x7ff605806398` and is now `0x5ffcb0`. `rip` was `0x7ff6054e1549` and is now `0x7ff6054e154e`. The instruction is 5 bytes long (`e8 c2 86 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 53 of 55, line 112: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff6054e154e <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e1550     <main.main_Pop_Regi…
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7c           6290044                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000230a
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff6054e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 20 (in hex `0x14`).
- **Registers:**  `rax` was `0x14` and is now `0x0`. `rip` was `0x7ff6054e154e` and is now `0x7ff6054e1550`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 55, line 113: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6054e1550 <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e1554     <main.main_Pop_Regi…
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7c           6290044                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6054e10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6055f8140    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 40 = 6291080 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe88`. `rip` was `0x7ff6054e1550` and is now `0x7ff6054e1554`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 55 of 55, line 114: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff6054e1554 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6054e10c9     <__tmainCRTStartup+…
  rbx 0x7ff605873490     140694631429264        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7c           6290044                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff605873498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6055f8140
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6054e10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff6054e1554` and is now `0x7ff6054e10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 4e 05 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `header.asm`: the source code

```nasm
;
; FILE: header.asm
;
; DESCRIPTION:
; Reads the header and the directory of a WAD file.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Load_File                                                ; loads a whole file into memory
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
File_Map:
  db        "../wads/book.wad", 0                               ; the map of this book
Form_Head:
  db        "%.4s with %d lumps, directory at %d", 10, 0        ; first line
Form_Lump:
  db        "%-8.8s  place %5d  size %5d", 10, 0                ; one line for each lump

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows what is in a WAD file.
;
; @details It works with the bytes of the file, without any table.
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
  lea       rcx, [File_Map]                                     ; load the name of the file
  call      Load_File                                           ; load all bytes
  test      rax, rax                                            ; is it there?
  jz        .main_Pop_Registers                                 ; branch if not
  mov       rbx, rax                                            ; keep the address
  mov       r12d, [rbx+4]                                       ; load the number of lumps
  mov       r13d, [rbx+8]                                       ; load the place of the directory
  lea       rcx, [Form_Head]                                    ; load address of the line
  mov       rdx, rbx                                            ; the first four letters
  mov       r8d, r12d                                           ; load the number
  mov       r9d, r13d                                           ; load the place
  call      printf                                              ; show the header
  add       r13, rbx                                            ; address of the first entry
.main_Next:
  lea       rcx, [Form_Lump]                                    ; load address of the line
  lea       rdx, [r13+8]                                        ; load address of the name
  mov       r8d, [r13]                                          ; load the place of the lump
  mov       r9d, [r13+4]                                        ; load its size
  call      printf                                              ; show the lump
  add       r13, 16                                             ; go to the next entry
  dec       r12d                                                ; one less to do
  jnz       .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                                          | **What it does**                                             |
| -------- | ------------------------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                                     | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `%include "engine.inc"`                           | It puts the text of the file "engine.inc" here, as if you had typed it. |
| 16       | `extern Load_File`                                | `Load_File` is not in this file. The linker finds it in another file. |
| 17       | `extern printf`                                   | `printf` is not in this file. The linker finds it in a library. |
| 19       | `global main`                                     | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 25       | `section .data`                                   | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 26       | `File_Map:`                                       | A name for the memory that follows. In the code, `File_Map` is the address of its first byte, and `[File_Map]` is what lies there. |
| 27       | `db "../wads/book.wad", 0`                        | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 28       | `Form_Head:`                                      | A name for the memory that follows. In the code, `Form_Head` is the address of its first byte, and `[Form_Head]` is what lies there. |
| 29       | `db "%.4s with %d lumps, directory at %d", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 30       | `Form_Lump:`                                      | A name for the memory that follows. In the code, `Form_Lump` is the address of its first byte, and `[Form_Lump]` is what lies there. |
| 31       | `db "%-8.8s place %5d size %5d", 10, 0`           | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 37       | `section .text`                                   | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 47       | `main:`                                           | The function `main` begins here. What it does: Shows what is in a WAD file. |
| 48       | `.main_Push_Registers:`                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 49       | `push rbx`                                        | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 50       | `push r12`                                        | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 51       | `push r13`                                        | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 52       | `sub rsp, 32`                                     | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 53       | `lea rcx, [File_Map]`                             | It works out the address of `File_Map` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 54       | `call Load_File`                                  | It calls the function `Load_File`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_File`. When `Load_File` is done, its `ret` comes back to the next line. What `Load_File` does: Loads a whole file into memory. |
| 55       | `test rax, rax`                                   | It looks at `rax` without changing it. ZF becomes 1 if `rax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 56       | `jz .main_Pop_Registers`                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Pop_Registers`. If no, it simply goes on with the next line. |
| 57       | `mov rbx, rax`                                    | It copies the number in `rax` into `rbx`. `rax` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 58       | `mov r12d, [rbx+4]`                               | It goes to the memory at the address in `rbx` plus 4, reads 4 bytes and copies them into `r12d`. The memory keeps its number. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 59       | `mov r13d, [rbx+8]`                               | It goes to the memory at the address in `rbx` plus 8, reads 4 bytes and copies them into `r13d`. The memory keeps its number. The old number in `r13d` is gone. Writing to `r13d` sets the upper half of `r13` to 0. No flag changes. |
| 60       | `lea rcx, [Form_Head]`                            | It works out the address of `Form_Head` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 61       | `mov rdx, rbx`                                    | It copies the number in `rbx` into `rdx`. `rbx` keeps its number, the old number in `rdx` is gone. No flag changes. |
| 62       | `mov r8d, r12d`                                   | It copies the number in `r12d` into `r8d`. `r12d` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 63       | `mov r9d, r13d`                                   | It copies the number in `r13d` into `r9d`. `r13d` keeps its number, the old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 64       | `call printf`                                     | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 65       | `add r13, rbx`                                    | It adds the number in `rbx` to `r13` (8 bytes). The sum stays in `r13`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 66       | `.main_Next:`                                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 67       | `lea rcx, [Form_Lump]`                            | It works out the address of `Form_Lump` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 68       | `lea rdx, [r13+8]`                                | It works out the address in `r13` plus 8 and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 69       | `mov r8d, [r13]`                                  | It goes to the memory at the address in `r13`, reads 4 bytes and copies them into `r8d`. The memory keeps its number. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 70       | `mov r9d, [r13+4]`                                | It goes to the memory at the address in `r13` plus 4, reads 4 bytes and copies them into `r9d`. The memory keeps its number. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 71       | `call printf`                                     | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 72       | `add r13, 16`                                     | It adds the number 16 to `r13` (8 bytes). The sum stays in `r13`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 73       | `dec r12d`                                        | It subtracts 1 from `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 74       | `jnz .main_Next`                                  | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 75       | `.main_Pop_Registers:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 76       | `xor eax, eax`                                    | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 77       | `add rsp, 32`                                     | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 78       | `pop r13`                                         | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 79       | `pop r12`                                         | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 80       | `pop rbx`                                         | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 81       | `ret`                                             | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `header` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK077
PS> ..\engine\build.ps1 header
Built: header.exe
PS> gdb -q .\header.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6c5dd1450 in main ()
(gdb) x/i $rip
=> 0x7ff6c5dd1450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 77 header
```

#### Step 1 of 111, line 49: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd1450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c61635d0     140697862026704        r8  0x6aeb10           7006992              * rip    0x7ff6c5dd1451     <main+1>
  rbx 0x7ff6c6163490     140697862026384        r9  0x69f4b8           6943928                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xc14a9ffe65e6     212526255990246        cs     0x33               51
  rdx 0x69e360           6939488                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x69e360           6939488                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6c5ee80c0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff6c6163490` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff6c5dd1450` and is now `0x7ff6c5dd1451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `90 34 16 c6 f6 7f 00 00`. As a number that is `0x7ff6c6163490`.

#### Step 2 of 111, line 50: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd1451 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c61635d0     140697862026704        r8  0x6aeb10           7006992              * rip    0x7ff6c5dd1453     <main+3>
  rbx 0x7ff6c6163490     140697862026384        r9  0x69f4b8           6943928                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xc14a9ffe65e6     212526255990246        cs     0x33               51
  rdx 0x69e360           6939488                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x69e360           6939488                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff6c6163490
0x5ffe88:    0x00007ff6c5dd10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6c5ee80c0    0x00000000005ffedc
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff6c5dd1451` and is now `0x7ff6c5dd1453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 111, line 51: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd1453 <main+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c61635d0     140697862026704        r8  0x6aeb10           7006992              * rip    0x7ff6c5dd1455     <main+5>
  rbx 0x7ff6c6163490     140697862026384        r9  0x69f4b8           6943928                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xc14a9ffe65e6     212526255990246        cs     0x33               51
  rdx 0x69e360           6939488                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x69e360           6939488                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe70           0x5ffe70               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6c5ee80c0
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe78` becomes `0x5ffe70`. Then the number 6939488 (in hex `0x69e360`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe70`. `rip` was `0x7ff6c5dd1453` and is now `0x7ff6c5dd1455`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe70`, holds `60 e3 69 00 00 00 00 00`. As a number that is 6939488 (in hex `0x69e360`).

#### Step 4 of 111, line 52: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd1455 <main+5>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c61635d0     140697862026704        r8  0x6aeb10           7006992              * rip    0x7ff6c5dd1459     <main+9>
  rbx 0x7ff6c6163490     140697862026384        r9  0x69f4b8           6943928                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xc14a9ffe65e6     212526255990246        cs     0x33               51
  rdx 0x69e360           6939488                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x69e360           6939488                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `rsp` held 6291056 (in hex `0x5ffe70`). The processor calculates 6291056 − 32 = 6291024 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe70` and is now `0x5ffe50`. `rip` was `0x7ff6c5dd1455` and is now `0x7ff6c5dd1459`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 5 of 111, line 53: `lea rcx, [File_Map]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd1459 <main+9>:    lea    rcx,[rip+0x119ba0]        # 0x7ff6c5eeb000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c61635d0     140697862026704        r8  0x6aeb10           7006992              * rip    0x7ff6c5dd1460     <main+16>
  rbx 0x7ff6c6163490     140697862026384        r9  0x69f4b8           6943928                eflags 0x206              [ PF IF ]
* rcx 0x7ff6c5eeb000     140697859436544        r10 0xc14a9ffe65e6     212526255990246        cs     0x33               51
  rdx 0x69e360           6939488                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x69e360           6939488                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6c5eeb000` goes into `rcx`. This is the address of `File_Map`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff6c5eeb000`. `rip` was `0x7ff6c5dd1459` and is now `0x7ff6c5dd1460`. The instruction is 7 bytes long (`48 8d 0d a0 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 111, line 54: `call Load_File`

*load all bytes*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd1460 <main+16>:    call   0x7ff6c5dd4930 <Load_File>
(gdb) nexti
(gdb) info registers
* rax 0x6b0ad0           7015120              * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd1465     <main+21>
  rbx 0x7ff6c6163490     140697862026384      * r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x69e360           6939488                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** It calls a function that we did not write: `Load_File`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 7015120 (in hex `0x6b0ad0`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6c61635d0` and is now `0x6b0ad0`. `rcx` was `0x7ff6c5eeb000` and is now `0x5ffdc0`. `rdx` was `0x69e360` and is now `0x10000`. `r8` was `0x6aeb10` and is now `0x7ffffffffffffffc`. `r9` was `0x69f4b8` and is now `0x0`. `r10` was `0xc14a9ffe65e6` and is now `0x0`. `r11` was `0x5ffe88` and is now `0x246`. `rip` was `0x7ff6c5dd1460` and is now `0x7ff6c5dd1465`. The instruction is 5 bytes long (`e8 cb 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 7 of 111, line 55: `test rax, rax`

*is it there?*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd1465 <main+21>:    test   rax,rax
(gdb) stepi
(gdb) info registers
  rax 0x6b0ad0           7015120                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd1468     <main+24>
  rbx 0x7ff6c6163490     140697862026384        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x69e360           6939488                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `test` looks at `rax`, which holds 7015120 (in hex `0x6b0ad0`). It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6c5dd1465` and is now `0x7ff6c5dd1468`. The instruction is 3 bytes long (`48 85 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 111, line 56: `jz .main_Pop_Registers`

*branch if not*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd1468 <main+24>:    je     0x7ff6c5dd14ae <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x6b0ad0           7015120                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd146a     <main+26>
  rbx 0x7ff6c6163490     140697862026384        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x69e360           6939488                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6c5dd1468` and is now `0x7ff6c5dd146a`. The instruction is 2 bytes long (`74 44`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 111, line 57: `mov rbx, rax`

*keep the address*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd146a <main+26>:    mov    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x6b0ad0           7015120                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd146d     <main+29>
* rbx 0x6b0ad0           7015120                r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x69e360           6939488                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** It copies 8 bytes from `rax` into `rbx`. The number is 7015120 (in hex `0x6b0ad0`). Before, `rbx` held `0x7ff6c6163490`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x7ff6c6163490` and is now `0x6b0ad0`. `rip` was `0x7ff6c5dd146a` and is now `0x7ff6c5dd146d`. The instruction is 3 bytes long (`48 89 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 111, line 58: `mov r12d, [rbx+4]`

*load the number of lumps*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd146d <main+29>:    mov    r12d,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x6b0ad4
0x6b0ad4:    0x0b    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x6b0ad0           7015120                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd1471     <main+33>
  rbx 0x6b0ad0           7015120                r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0xb                11                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x69e360           6939488                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
(gdb) x/4xb 0x6b0ad4
0x6b0ad4:    0x0b    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds 7015120 (in hex `0x6b0ad0`). It calculates `rbx+0x4` and gets `0x6b0ad4`. It copies 4 bytes from the memory at `[rbx+4]` into `r12d`. The number is 11 (in hex `0xb`). Before, `r12d` held `1`. That old number is gone now. The memory at `[rbx+4]` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x1` and is now `0xb`. `rip` was `0x7ff6c5dd146d` and is now `0x7ff6c5dd1471`. The instruction is 4 bytes long (`44 8b 63 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x6b0ad4`: `0b 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 11 (in hex `0xb`).

#### Step 11 of 111, line 59: `mov r13d, [rbx+8]`

*load the place of the directory*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd1471 <main+33>:    mov    r13d,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x6b0ad8
0x6b0ad8:    0xe8    0x1d    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x6b0ad0           7015120                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd1475     <main+37>
  rbx 0x6b0ad0           7015120                r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb                11                     ds     0x2b               43
  rdi 0x3f               63                   * r13 0x1de8             7656                   es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
(gdb) x/4xb 0x6b0ad8
0x6b0ad8:    0xe8    0x1d    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds 7015120 (in hex `0x6b0ad0`). It calculates `rbx+0x8` and gets `0x6b0ad8`. It copies 4 bytes from the memory at `[rbx+8]` into `r13d`. The number is 7656 (in hex `0x1de8`). Before, `r13d` held `0x69e360`. That old number is gone now. The memory at `[rbx+8]` still holds its number, because `mov` only copies. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0x69e360` and is now `0x1de8`. `rip` was `0x7ff6c5dd1471` and is now `0x7ff6c5dd1475`. The instruction is 4 bytes long (`44 8b 6b 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x6b0ad8`: `e8 1d 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 7656 (in hex `0x1de8`).

#### Step 12 of 111, line 60: `lea rcx, [Form_Head]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd1475 <main+37>:    lea    rcx,[rip+0x119b95]        # 0x7ff6c5eeb011 <Form_Head>
(gdb) stepi
(gdb) info registers
  rax 0x6b0ad0           7015120                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd147c     <main+44>
  rbx 0x6b0ad0           7015120                r9  0x0                0                      eflags 0x202              [ IF ]
* rcx 0x7ff6c5eeb011     140697859436561        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb                11                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x1de8             7656                   es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6c5eeb011` goes into `rcx`. This is the address of `Form_Head`.
- **Registers:**  `rcx` was `0x5ffdc0` and is now `0x7ff6c5eeb011`. `rip` was `0x7ff6c5dd1475` and is now `0x7ff6c5dd147c`. The instruction is 7 bytes long (`48 8d 0d 95 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 111, line 61: `mov rdx, rbx`

*the first four letters*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd147c <main+44>:    mov    rdx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x6b0ad0           7015120                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd147f     <main+47>
  rbx 0x6b0ad0           7015120                r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ff6c5eeb011     140697859436561        r10 0x0                0                      cs     0x33               51
* rdx 0x6b0ad0           7015120                r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb                11                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x1de8             7656                   es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** It copies 8 bytes from `rbx` into `rdx`. The number is 7015120 (in hex `0x6b0ad0`). Before, `rdx` held 65536 (in hex `0x10000`). That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x10000` and is now `0x6b0ad0`. `rip` was `0x7ff6c5dd147c` and is now `0x7ff6c5dd147f`. The instruction is 3 bytes long (`48 89 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 111, line 62: `mov r8d, r12d`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd147f <main+47>:    mov    r8d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x6b0ad0           7015120              * r8  0xb                11                   * rip    0x7ff6c5dd1482     <main+50>
  rbx 0x6b0ad0           7015120                r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ff6c5eeb011     140697859436561        r10 0x0                0                      cs     0x33               51
  rdx 0x6b0ad0           7015120                r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb                11                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x1de8             7656                   es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** It copies 4 bytes from `r12d` into `r8d`. The number is 11 (in hex `0xb`). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0xb`. `rip` was `0x7ff6c5dd147f` and is now `0x7ff6c5dd1482`. The instruction is 3 bytes long (`45 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 111, line 63: `mov r9d, r13d`

*load the place*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd1482 <main+50>:    mov    r9d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x6b0ad0           7015120                r8  0xb                11                   * rip    0x7ff6c5dd1485     <main+53>
  rbx 0x6b0ad0           7015120              * r9  0x1de8             7656                   eflags 0x202              [ IF ]
  rcx 0x7ff6c5eeb011     140697859436561        r10 0x0                0                      cs     0x33               51
  rdx 0x6b0ad0           7015120                r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb                11                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x1de8             7656                   es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** It copies 4 bytes from `r13d` into `r9d`. The number is 7656 (in hex `0x1de8`). Before, `r9d` held `0`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x0` and is now `0x1de8`. `rip` was `0x7ff6c5dd1482` and is now `0x7ff6c5dd1485`. The instruction is 3 bytes long (`45 89 e9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 111, line 64: `call printf`

*show the header*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd1485 <main+53>:    call   0x7ff6c5ee9b90 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x26               38                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd148a     <main+58>
  rbx 0x6b0ad0           7015120              * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6c           6290028                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xb                11                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x1de8             7656                   es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b0ad0
0x5ffe60:    0x000000000000000b    0x0000000000001de8
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 38 (in hex `0x26`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x6b0ad0` and is now `0x26`. `rcx` was `0x7ff6c5eeb011` and is now `0x5ffda0`. `rdx` was `0x6b0ad0` and is now `0x10000`. `r8` was `0xb` and is now `0x7ffffffffffffffc`. `r9` was `0x1de8` and is now `0x2042`. `r10` was `0x0` and is now `0x5ffa6c`. `r11` was `0x246` and is now `0x5ffca0`. `rip` was `0x7ff6c5dd1485` and is now `0x7ff6c5dd148a`. The instruction is 5 bytes long (`e8 06 87 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 17 of 111, line 65: `add r13, rbx`

*address of the first entry*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd148a <main+58>:    add    r13,rbx
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd148d     <main.main_Next>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xb                11                     ds     0x2b               43
  rdi 0x3f               63                   * r13 0x6b28b8           7022776                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b0ad0
0x5ffe60:    0x000000000000000b    0x0000000000001de8
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `r13` held 7656 (in hex `0x1de8`). `rbx` holds 7015120 (in hex `0x6b0ad0`). The processor calculates 7656 + 7015120 = 7022776 and puts the result into `r13`.
- **Registers:**  `r13` was `0x1de8` and is now `0x6b28b8`. `rip` was `0x7ff6c5dd148a` and is now `0x7ff6c5dd148d`. The instruction is 3 bytes long (`49 01 dd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 111, line 67: `lea rcx, [Form_Lump]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd148d <main.main_Next>:    lea    rcx,[rip+0x119ba2]        # 0x7ff6c5eeb036 <Form_Lump>
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd1494     <main.main_Next+7>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xb                11                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b28b8           7022776                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b0ad0
0x5ffe60:    0x000000000000000b    0x0000000000001de8
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6c5eeb036` goes into `rcx`. This is the address of `Form_Lump`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff6c5eeb036`. `rip` was `0x7ff6c5dd148d` and is now `0x7ff6c5dd1494`. The instruction is 7 bytes long (`48 8d 0d a2 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 111, line 68: `lea rdx, [r13+8]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd1494 <main.main_Next+7>:    lea    rdx,[r13+0x8]
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd1498     <main.main_Next+11>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6c           6290028                cs     0x33               51
* rdx 0x6b28c0           7022784                r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xb                11                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b28b8           7022776                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b0ad0
0x5ffe60:    0x000000000000000b    0x0000000000001de8
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r13` holds 7022776 (in hex `0x6b28b8`). The result 7022784 (in hex `0x6b28c0`) goes into `rdx`.
- **Registers:**  `rdx` was `0x10000` and is now `0x6b28c0`. `rip` was `0x7ff6c5dd1494` and is now `0x7ff6c5dd1498`. The instruction is 4 bytes long (`49 8d 55 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 111, line 69: `mov r8d, [r13]`

*load the place of the lump*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd1498 <main.main_Next+11>:    mov    r8d,DWORD PTR [r13+0x0]
(gdb) x/4xb 0x6b28b8
0x6b28b8:    0x0c    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x26               38                   * r8  0xc                12                   * rip    0x7ff6c5dd149c     <main.main_Next+15>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x6b28c0           7022784                r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xb                11                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b28b8           7022776                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b0ad0
0x5ffe60:    0x000000000000000b    0x0000000000001de8
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
(gdb) x/4xb 0x6b28b8
0x6b28b8:    0x0c    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds 7022776 (in hex `0x6b28b8`). It calculates `r13+0x0` and gets `0x6b28b8`. It copies 4 bytes from the memory at `[r13]` into `r8d`. The number is 12 (in hex `0xc`). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. The memory at `[r13]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0xc`. `rip` was `0x7ff6c5dd1498` and is now `0x7ff6c5dd149c`. The instruction is 4 bytes long (`45 8b 45 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x6b28b8`: `0c 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 12 (in hex `0xc`).

#### Step 21 of 111, line 70: `mov r9d, [r13+4]`

*load its size*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd149c <main.main_Next+15>:    mov    r9d,DWORD PTR [r13+0x4]
(gdb) x/4xb 0x6b28bc
0x6b28bc:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r8  0xc                12                   * rip    0x7ff6c5dd14a0     <main.main_Next+19>
  rbx 0x6b0ad0           7015120              * r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x6b28c0           7022784                r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xb                11                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b28b8           7022776                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b0ad0
0x5ffe60:    0x000000000000000b    0x0000000000001de8
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
(gdb) x/4xb 0x6b28bc
0x6b28bc:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds 7022776 (in hex `0x6b28b8`). It calculates `r13+0x4` and gets `0x6b28bc`. It copies 4 bytes from the memory at `[r13+4]` into `r9d`. The number is `0`. Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. The memory at `[r13+4]` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0x0`. `rip` was `0x7ff6c5dd149c` and is now `0x7ff6c5dd14a0`. The instruction is 4 bytes long (`45 8b 4d 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x6b28bc`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 22 of 111, line 71: `call printf`

*show the lump*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14a0 <main.main_Next+19>:    call   0x7ff6c5ee9b90 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x22               34                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd14a5     <main.main_Next+24>
  rbx 0x6b0ad0           7015120              * r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xb                11                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b28b8           7022776                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b28c0
0x5ffe60:    0x000000000000000c    0x0000000000000000
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 34 (in hex `0x22`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x26` and is now `0x22`. `rcx` was `0x7ff6c5eeb036` and is now `0x5ffda0`. `rdx` was `0x6b28c0` and is now `0x10000`. `r8` was `0xc` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x2042`. `r10` was `0x5ffa6c` and is now `0x5ffa6f`. `rip` was `0x7ff6c5dd14a0` and is now `0x7ff6c5dd14a5`. The instruction is 5 bytes long (`e8 eb 86 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 23 of 111, line 72: `add r13, 16`

*go to the next entry*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14a5 <main.main_Next+24>:    add    r13,0x10
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd14a9     <main.main_Next+28>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xb                11                     ds     0x2b               43
  rdi 0x3f               63                   * r13 0x6b28c8           7022792                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b28c0
0x5ffe60:    0x000000000000000c    0x0000000000000000
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `r13` held 7022776 (in hex `0x6b28b8`). The processor calculates 7022776 + 16 = 7022792 and puts the result into `r13`.
- **Registers:**  `r13` was `0x6b28b8` and is now `0x6b28c8`. `rip` was `0x7ff6c5dd14a5` and is now `0x7ff6c5dd14a9`. The instruction is 4 bytes long (`49 83 c5 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 111, line 73: `dec r12d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14a9 <main.main_Next+28>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd14ac     <main.main_Next+31>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b28c8           7022792                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b28c0
0x5ffe60:    0x000000000000000c    0x0000000000000000
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `r12d` held 11 (in hex `0xb`). `dec` subtracts 1, and now it holds 10 (in hex `0xa`).
- **Registers:**  `r12` was `0xb` and is now `0xa`. `rip` was `0x7ff6c5dd14a9` and is now `0x7ff6c5dd14ac`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 111, line 74: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14ac <main.main_Next+31>:    jne    0x7ff6c5dd148d <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd148d     <main.main_Next>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b28c8           7022792                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b28c0
0x5ffe60:    0x000000000000000c    0x0000000000000000
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6c5dd14ac` and is now `0x7ff6c5dd148d`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 111, line 67: `lea rcx, [Form_Lump]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd148d <main.main_Next>:    lea    rcx,[rip+0x119ba2]        # 0x7ff6c5eeb036 <Form_Lump>
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd1494     <main.main_Next+7>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b28c8           7022792                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b28c0
0x5ffe60:    0x000000000000000c    0x0000000000000000
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6c5eeb036` goes into `rcx`. This is the address of `Form_Lump`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff6c5eeb036`. `rip` was `0x7ff6c5dd148d` and is now `0x7ff6c5dd1494`. The instruction is 7 bytes long (`48 8d 0d a2 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 111, line 68: `lea rdx, [r13+8]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd1494 <main.main_Next+7>:    lea    rdx,[r13+0x8]
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd1498     <main.main_Next+11>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x6b28d0           7022800                r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b28c8           7022792                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b28c0
0x5ffe60:    0x000000000000000c    0x0000000000000000
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r13` holds 7022792 (in hex `0x6b28c8`). The result 7022800 (in hex `0x6b28d0`) goes into `rdx`.
- **Registers:**  `rdx` was `0x10000` and is now `0x6b28d0`. `rip` was `0x7ff6c5dd1494` and is now `0x7ff6c5dd1498`. The instruction is 4 bytes long (`49 8d 55 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 111, line 69: `mov r8d, [r13]`

*load the place of the lump*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd1498 <main.main_Next+11>:    mov    r8d,DWORD PTR [r13+0x0]
(gdb) x/4xb 0x6b28c8
0x6b28c8:    0x0c    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x22               34                   * r8  0xc                12                   * rip    0x7ff6c5dd149c     <main.main_Next+15>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x6b28d0           7022800                r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b28c8           7022792                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b28c0
0x5ffe60:    0x000000000000000c    0x0000000000000000
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
(gdb) x/4xb 0x6b28c8
0x6b28c8:    0x0c    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds 7022792 (in hex `0x6b28c8`). It calculates `r13+0x0` and gets `0x6b28c8`. It copies 4 bytes from the memory at `[r13]` into `r8d`. The number is 12 (in hex `0xc`). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. The memory at `[r13]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0xc`. `rip` was `0x7ff6c5dd1498` and is now `0x7ff6c5dd149c`. The instruction is 4 bytes long (`45 8b 45 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x6b28c8`: `0c 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 12 (in hex `0xc`).

#### Step 29 of 111, line 70: `mov r9d, [r13+4]`

*load its size*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd149c <main.main_Next+15>:    mov    r9d,DWORD PTR [r13+0x4]
(gdb) x/4xb 0x6b28cc
0x6b28cc:    0xd2    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0xc                12                   * rip    0x7ff6c5dd14a0     <main.main_Next+19>
  rbx 0x6b0ad0           7015120              * r9  0xd2               210                    eflags 0x206              [ PF IF ]
  rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x6b28d0           7022800                r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b28c8           7022792                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b28c0
0x5ffe60:    0x000000000000000c    0x0000000000000000
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
(gdb) x/4xb 0x6b28cc
0x6b28cc:    0xd2    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds 7022792 (in hex `0x6b28c8`). It calculates `r13+0x4` and gets `0x6b28cc`. It copies 4 bytes from the memory at `[r13+4]` into `r9d`. The number is 210 (in hex `0xd2`). Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. The memory at `[r13+4]` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0xd2`. `rip` was `0x7ff6c5dd149c` and is now `0x7ff6c5dd14a0`. The instruction is 4 bytes long (`45 8b 4d 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x6b28cc`: `d2 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 210 (in hex `0xd2`).

#### Step 30 of 111, line 71: `call printf`

*show the lump*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14a0 <main.main_Next+19>:    call   0x7ff6c5ee9b90 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x22               34                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd14a5     <main.main_Next+24>
  rbx 0x6b0ad0           7015120              * r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6d           6290029                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b28c8           7022792                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b28d0
0x5ffe60:    0x000000000000000c    0x00000000000000d2
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 34 (in hex `0x22`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6c5eeb036` and is now `0x5ffda0`. `rdx` was `0x6b28d0` and is now `0x10000`. `r8` was `0xc` and is now `0x7ffffffffffffffc`. `r9` was `0xd2` and is now `0x2042`. `r10` was `0x5ffa6f` and is now `0x5ffa6d`. `rip` was `0x7ff6c5dd14a0` and is now `0x7ff6c5dd14a5`. The instruction is 5 bytes long (`e8 eb 86 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 31 of 111, line 72: `add r13, 16`

*go to the next entry*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14a5 <main.main_Next+24>:    add    r13,0x10
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd14a9     <main.main_Next+28>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                   * r13 0x6b28d8           7022808                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b28d0
0x5ffe60:    0x000000000000000c    0x00000000000000d2
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `r13` held 7022792 (in hex `0x6b28c8`). The processor calculates 7022792 + 16 = 7022808 and puts the result into `r13`.
- **Registers:**  `r13` was `0x6b28c8` and is now `0x6b28d8`. `rip` was `0x7ff6c5dd14a5` and is now `0x7ff6c5dd14a9`. The instruction is 4 bytes long (`49 83 c5 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 111, line 73: `dec r12d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14a9 <main.main_Next+28>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd14ac     <main.main_Next+31>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x9                9                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b28d8           7022808                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b28d0
0x5ffe60:    0x000000000000000c    0x00000000000000d2
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `r12d` held 10 (in hex `0xa`). `dec` subtracts 1, and now it holds `9`.
- **Registers:**  `r12` was `0xa` and is now `0x9`. `rip` was `0x7ff6c5dd14a9` and is now `0x7ff6c5dd14ac`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 111, line 74: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14ac <main.main_Next+31>:    jne    0x7ff6c5dd148d <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd148d     <main.main_Next>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x9                9                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b28d8           7022808                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b28d0
0x5ffe60:    0x000000000000000c    0x00000000000000d2
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6c5dd14ac` and is now `0x7ff6c5dd148d`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 111, line 67: `lea rcx, [Form_Lump]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd148d <main.main_Next>:    lea    rcx,[rip+0x119ba2]        # 0x7ff6c5eeb036 <Form_Lump>
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd1494     <main.main_Next+7>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x9                9                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b28d8           7022808                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b28d0
0x5ffe60:    0x000000000000000c    0x00000000000000d2
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6c5eeb036` goes into `rcx`. This is the address of `Form_Lump`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff6c5eeb036`. `rip` was `0x7ff6c5dd148d` and is now `0x7ff6c5dd1494`. The instruction is 7 bytes long (`48 8d 0d a2 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 111, line 68: `lea rdx, [r13+8]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd1494 <main.main_Next+7>:    lea    rdx,[r13+0x8]
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd1498     <main.main_Next+11>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6d           6290029                cs     0x33               51
* rdx 0x6b28e0           7022816                r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x9                9                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b28d8           7022808                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b28d0
0x5ffe60:    0x000000000000000c    0x00000000000000d2
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r13` holds 7022808 (in hex `0x6b28d8`). The result 7022816 (in hex `0x6b28e0`) goes into `rdx`.
- **Registers:**  `rdx` was `0x10000` and is now `0x6b28e0`. `rip` was `0x7ff6c5dd1494` and is now `0x7ff6c5dd1498`. The instruction is 4 bytes long (`49 8d 55 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 111, line 69: `mov r8d, [r13]`

*load the place of the lump*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd1498 <main.main_Next+11>:    mov    r8d,DWORD PTR [r13+0x0]
(gdb) x/4xb 0x6b28d8
0x6b28d8:    0xde    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x22               34                   * r8  0xde               222                  * rip    0x7ff6c5dd149c     <main.main_Next+15>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x6b28e0           7022816                r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x9                9                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b28d8           7022808                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b28d0
0x5ffe60:    0x000000000000000c    0x00000000000000d2
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
(gdb) x/4xb 0x6b28d8
0x6b28d8:    0xde    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds 7022808 (in hex `0x6b28d8`). It calculates `r13+0x0` and gets `0x6b28d8`. It copies 4 bytes from the memory at `[r13]` into `r8d`. The number is 222 (in hex `0xde`). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. The memory at `[r13]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0xde`. `rip` was `0x7ff6c5dd1498` and is now `0x7ff6c5dd149c`. The instruction is 4 bytes long (`45 8b 45 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x6b28d8`: `de 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 222 (in hex `0xde`).

#### Step 37 of 111, line 70: `mov r9d, [r13+4]`

*load its size*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd149c <main.main_Next+15>:    mov    r9d,DWORD PTR [r13+0x4]
(gdb) x/4xb 0x6b28dc
0x6b28dc:    0x1a    0x04    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0xde               222                  * rip    0x7ff6c5dd14a0     <main.main_Next+19>
  rbx 0x6b0ad0           7015120              * r9  0x41a              1050                   eflags 0x206              [ PF IF ]
  rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x6b28e0           7022816                r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x9                9                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b28d8           7022808                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b28d0
0x5ffe60:    0x000000000000000c    0x00000000000000d2
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
(gdb) x/4xb 0x6b28dc
0x6b28dc:    0x1a    0x04    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds 7022808 (in hex `0x6b28d8`). It calculates `r13+0x4` and gets `0x6b28dc`. It copies 4 bytes from the memory at `[r13+4]` into `r9d`. The number is 1050 (in hex `0x41a`). Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. The memory at `[r13+4]` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0x41a`. `rip` was `0x7ff6c5dd149c` and is now `0x7ff6c5dd14a0`. The instruction is 4 bytes long (`45 8b 4d 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x6b28dc`: `1a 04 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 1050 (in hex `0x41a`).

#### Step 38 of 111, line 71: `call printf`

*show the lump*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14a0 <main.main_Next+19>:    call   0x7ff6c5ee9b90 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x22               34                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd14a5     <main.main_Next+24>
  rbx 0x6b0ad0           7015120              * r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6c           6290028                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x9                9                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b28d8           7022808                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b28e0
0x5ffe60:    0x00000000000000de    0x000000000000041a
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 34 (in hex `0x22`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6c5eeb036` and is now `0x5ffda0`. `rdx` was `0x6b28e0` and is now `0x10000`. `r8` was `0xde` and is now `0x7ffffffffffffffc`. `r9` was `0x41a` and is now `0x2042`. `r10` was `0x5ffa6d` and is now `0x5ffa6c`. `rip` was `0x7ff6c5dd14a0` and is now `0x7ff6c5dd14a5`. The instruction is 5 bytes long (`e8 eb 86 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 39 of 111, line 72: `add r13, 16`

*go to the next entry*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14a5 <main.main_Next+24>:    add    r13,0x10
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd14a9     <main.main_Next+28>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x9                9                      ds     0x2b               43
  rdi 0x3f               63                   * r13 0x6b28e8           7022824                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b28e0
0x5ffe60:    0x00000000000000de    0x000000000000041a
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `r13` held 7022808 (in hex `0x6b28d8`). The processor calculates 7022808 + 16 = 7022824 and puts the result into `r13`.
- **Registers:**  `r13` was `0x6b28d8` and is now `0x6b28e8`. `rip` was `0x7ff6c5dd14a5` and is now `0x7ff6c5dd14a9`. The instruction is 4 bytes long (`49 83 c5 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 111, line 73: `dec r12d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14a9 <main.main_Next+28>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd14ac     <main.main_Next+31>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x8                8                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b28e8           7022824                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b28e0
0x5ffe60:    0x00000000000000de    0x000000000000041a
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `r12d` held `9`. `dec` subtracts 1, and now it holds `8`.
- **Registers:**  `r12` was `0x9` and is now `0x8`. `rip` was `0x7ff6c5dd14a9` and is now `0x7ff6c5dd14ac`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 111, line 74: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14ac <main.main_Next+31>:    jne    0x7ff6c5dd148d <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd148d     <main.main_Next>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x8                8                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b28e8           7022824                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b28e0
0x5ffe60:    0x00000000000000de    0x000000000000041a
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6c5dd14ac` and is now `0x7ff6c5dd148d`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 111, line 67: `lea rcx, [Form_Lump]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd148d <main.main_Next>:    lea    rcx,[rip+0x119ba2]        # 0x7ff6c5eeb036 <Form_Lump>
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd1494     <main.main_Next+7>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x8                8                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b28e8           7022824                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b28e0
0x5ffe60:    0x00000000000000de    0x000000000000041a
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6c5eeb036` goes into `rcx`. This is the address of `Form_Lump`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff6c5eeb036`. `rip` was `0x7ff6c5dd148d` and is now `0x7ff6c5dd1494`. The instruction is 7 bytes long (`48 8d 0d a2 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 111, line 68: `lea rdx, [r13+8]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd1494 <main.main_Next+7>:    lea    rdx,[r13+0x8]
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd1498     <main.main_Next+11>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6c           6290028                cs     0x33               51
* rdx 0x6b28f0           7022832                r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x8                8                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b28e8           7022824                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b28e0
0x5ffe60:    0x00000000000000de    0x000000000000041a
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r13` holds 7022824 (in hex `0x6b28e8`). The result 7022832 (in hex `0x6b28f0`) goes into `rdx`.
- **Registers:**  `rdx` was `0x10000` and is now `0x6b28f0`. `rip` was `0x7ff6c5dd1494` and is now `0x7ff6c5dd1498`. The instruction is 4 bytes long (`49 8d 55 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 111, line 69: `mov r8d, [r13]`

*load the place of the lump*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd1498 <main.main_Next+11>:    mov    r8d,DWORD PTR [r13+0x0]
(gdb) x/4xb 0x6b28e8
0x6b28e8:    0xf8    0x04    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x22               34                   * r8  0x4f8              1272                 * rip    0x7ff6c5dd149c     <main.main_Next+15>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x6b28f0           7022832                r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x8                8                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b28e8           7022824                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b28e0
0x5ffe60:    0x00000000000000de    0x000000000000041a
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
(gdb) x/4xb 0x6b28e8
0x6b28e8:    0xf8    0x04    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds 7022824 (in hex `0x6b28e8`). It calculates `r13+0x0` and gets `0x6b28e8`. It copies 4 bytes from the memory at `[r13]` into `r8d`. The number is 1272 (in hex `0x4f8`). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. The memory at `[r13]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x4f8`. `rip` was `0x7ff6c5dd1498` and is now `0x7ff6c5dd149c`. The instruction is 4 bytes long (`45 8b 45 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x6b28e8`: `f8 04 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 1272 (in hex `0x4f8`).

#### Step 45 of 111, line 70: `mov r9d, [r13+4]`

*load its size*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd149c <main.main_Next+15>:    mov    r9d,DWORD PTR [r13+0x4]
(gdb) x/4xb 0x6b28ec
0x6b28ec:    0x42    0x09    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x4f8              1272                 * rip    0x7ff6c5dd14a0     <main.main_Next+19>
  rbx 0x6b0ad0           7015120              * r9  0x942              2370                   eflags 0x202              [ IF ]
  rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x6b28f0           7022832                r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x8                8                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b28e8           7022824                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b28e0
0x5ffe60:    0x00000000000000de    0x000000000000041a
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
(gdb) x/4xb 0x6b28ec
0x6b28ec:    0x42    0x09    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds 7022824 (in hex `0x6b28e8`). It calculates `r13+0x4` and gets `0x6b28ec`. It copies 4 bytes from the memory at `[r13+4]` into `r9d`. The number is 2370 (in hex `0x942`). Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. The memory at `[r13+4]` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0x942`. `rip` was `0x7ff6c5dd149c` and is now `0x7ff6c5dd14a0`. The instruction is 4 bytes long (`45 8b 4d 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x6b28ec`: `42 09 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 2370 (in hex `0x942`).

#### Step 46 of 111, line 71: `call printf`

*show the lump*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14a0 <main.main_Next+19>:    call   0x7ff6c5ee9b90 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x22               34                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd14a5     <main.main_Next+24>
  rbx 0x6b0ad0           7015120              * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x8                8                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b28e8           7022824                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b28f0
0x5ffe60:    0x00000000000004f8    0x0000000000000942
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 34 (in hex `0x22`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6c5eeb036` and is now `0x5ffda0`. `rdx` was `0x6b28f0` and is now `0x10000`. `r8` was `0x4f8` and is now `0x7ffffffffffffffc`. `r9` was `0x942` and is now `0x2042`. `rip` was `0x7ff6c5dd14a0` and is now `0x7ff6c5dd14a5`. The instruction is 5 bytes long (`e8 eb 86 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 47 of 111, line 72: `add r13, 16`

*go to the next entry*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14a5 <main.main_Next+24>:    add    r13,0x10
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd14a9     <main.main_Next+28>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x8                8                      ds     0x2b               43
  rdi 0x3f               63                   * r13 0x6b28f8           7022840                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b28f0
0x5ffe60:    0x00000000000004f8    0x0000000000000942
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `r13` held 7022824 (in hex `0x6b28e8`). The processor calculates 7022824 + 16 = 7022840 and puts the result into `r13`.
- **Registers:**  `r13` was `0x6b28e8` and is now `0x6b28f8`. `rip` was `0x7ff6c5dd14a5` and is now `0x7ff6c5dd14a9`. The instruction is 4 bytes long (`49 83 c5 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 111, line 73: `dec r12d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14a9 <main.main_Next+28>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd14ac     <main.main_Next+31>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x7                7                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b28f8           7022840                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b28f0
0x5ffe60:    0x00000000000004f8    0x0000000000000942
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `r12d` held `8`. `dec` subtracts 1, and now it holds `7`.
- **Registers:**  `r12` was `0x8` and is now `0x7`. `rip` was `0x7ff6c5dd14a9` and is now `0x7ff6c5dd14ac`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 111, line 74: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14ac <main.main_Next+31>:    jne    0x7ff6c5dd148d <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd148d     <main.main_Next>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7                7                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b28f8           7022840                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b28f0
0x5ffe60:    0x00000000000004f8    0x0000000000000942
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6c5dd14ac` and is now `0x7ff6c5dd148d`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 111, line 67: `lea rcx, [Form_Lump]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd148d <main.main_Next>:    lea    rcx,[rip+0x119ba2]        # 0x7ff6c5eeb036 <Form_Lump>
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd1494     <main.main_Next+7>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7                7                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b28f8           7022840                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b28f0
0x5ffe60:    0x00000000000004f8    0x0000000000000942
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6c5eeb036` goes into `rcx`. This is the address of `Form_Lump`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff6c5eeb036`. `rip` was `0x7ff6c5dd148d` and is now `0x7ff6c5dd1494`. The instruction is 7 bytes long (`48 8d 0d a2 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 111, line 68: `lea rdx, [r13+8]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd1494 <main.main_Next+7>:    lea    rdx,[r13+0x8]
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd1498     <main.main_Next+11>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6c           6290028                cs     0x33               51
* rdx 0x6b2900           7022848                r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7                7                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b28f8           7022840                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b28f0
0x5ffe60:    0x00000000000004f8    0x0000000000000942
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r13` holds 7022840 (in hex `0x6b28f8`). The result 7022848 (in hex `0x6b2900`) goes into `rdx`.
- **Registers:**  `rdx` was `0x10000` and is now `0x6b2900`. `rip` was `0x7ff6c5dd1494` and is now `0x7ff6c5dd1498`. The instruction is 4 bytes long (`49 8d 55 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 111, line 69: `mov r8d, [r13]`

*load the place of the lump*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd1498 <main.main_Next+11>:    mov    r8d,DWORD PTR [r13+0x0]
(gdb) x/4xb 0x6b28f8
0x6b28f8:    0x3a    0x0e    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x22               34                   * r8  0xe3a              3642                 * rip    0x7ff6c5dd149c     <main.main_Next+15>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x6b2900           7022848                r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7                7                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b28f8           7022840                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b28f0
0x5ffe60:    0x00000000000004f8    0x0000000000000942
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
(gdb) x/4xb 0x6b28f8
0x6b28f8:    0x3a    0x0e    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds 7022840 (in hex `0x6b28f8`). It calculates `r13+0x0` and gets `0x6b28f8`. It copies 4 bytes from the memory at `[r13]` into `r8d`. The number is 3642 (in hex `0xe3a`). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. The memory at `[r13]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0xe3a`. `rip` was `0x7ff6c5dd1498` and is now `0x7ff6c5dd149c`. The instruction is 4 bytes long (`45 8b 45 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x6b28f8`: `3a 0e 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 3642 (in hex `0xe3a`).

#### Step 53 of 111, line 70: `mov r9d, [r13+4]`

*load its size*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd149c <main.main_Next+15>:    mov    r9d,DWORD PTR [r13+0x4]
(gdb) x/4xb 0x6b28fc
0x6b28fc:    0x3c    0x01    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0xe3a              3642                 * rip    0x7ff6c5dd14a0     <main.main_Next+19>
  rbx 0x6b0ad0           7015120              * r9  0x13c              316                    eflags 0x202              [ IF ]
  rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x6b2900           7022848                r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7                7                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b28f8           7022840                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b28f0
0x5ffe60:    0x00000000000004f8    0x0000000000000942
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
(gdb) x/4xb 0x6b28fc
0x6b28fc:    0x3c    0x01    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds 7022840 (in hex `0x6b28f8`). It calculates `r13+0x4` and gets `0x6b28fc`. It copies 4 bytes from the memory at `[r13+4]` into `r9d`. The number is 316 (in hex `0x13c`). Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. The memory at `[r13+4]` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0x13c`. `rip` was `0x7ff6c5dd149c` and is now `0x7ff6c5dd14a0`. The instruction is 4 bytes long (`45 8b 4d 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x6b28fc`: `3c 01 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 316 (in hex `0x13c`).

#### Step 54 of 111, line 71: `call printf`

*show the lump*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14a0 <main.main_Next+19>:    call   0x7ff6c5ee9b90 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x22               34                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd14a5     <main.main_Next+24>
  rbx 0x6b0ad0           7015120              * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6d           6290029                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7                7                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b28f8           7022840                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2900
0x5ffe60:    0x0000000000000e3a    0x000000000000013c
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 34 (in hex `0x22`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6c5eeb036` and is now `0x5ffda0`. `rdx` was `0x6b2900` and is now `0x10000`. `r8` was `0xe3a` and is now `0x7ffffffffffffffc`. `r9` was `0x13c` and is now `0x2042`. `r10` was `0x5ffa6c` and is now `0x5ffa6d`. `rip` was `0x7ff6c5dd14a0` and is now `0x7ff6c5dd14a5`. The instruction is 5 bytes long (`e8 eb 86 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 55 of 111, line 72: `add r13, 16`

*go to the next entry*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14a5 <main.main_Next+24>:    add    r13,0x10
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd14a9     <main.main_Next+28>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7                7                      ds     0x2b               43
  rdi 0x3f               63                   * r13 0x6b2908           7022856                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2900
0x5ffe60:    0x0000000000000e3a    0x000000000000013c
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `r13` held 7022840 (in hex `0x6b28f8`). The processor calculates 7022840 + 16 = 7022856 and puts the result into `r13`.
- **Registers:**  `r13` was `0x6b28f8` and is now `0x6b2908`. `rip` was `0x7ff6c5dd14a5` and is now `0x7ff6c5dd14a9`. The instruction is 4 bytes long (`49 83 c5 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 111, line 73: `dec r12d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14a9 <main.main_Next+28>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd14ac     <main.main_Next+31>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x6                6                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2908           7022856                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2900
0x5ffe60:    0x0000000000000e3a    0x000000000000013c
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `r12d` held `7`. `dec` subtracts 1, and now it holds `6`.
- **Registers:**  `r12` was `0x7` and is now `0x6`. `rip` was `0x7ff6c5dd14a9` and is now `0x7ff6c5dd14ac`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 111, line 74: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14ac <main.main_Next+31>:    jne    0x7ff6c5dd148d <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd148d     <main.main_Next>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2908           7022856                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2900
0x5ffe60:    0x0000000000000e3a    0x000000000000013c
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6c5dd14ac` and is now `0x7ff6c5dd148d`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 111, line 67: `lea rcx, [Form_Lump]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd148d <main.main_Next>:    lea    rcx,[rip+0x119ba2]        # 0x7ff6c5eeb036 <Form_Lump>
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd1494     <main.main_Next+7>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2908           7022856                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2900
0x5ffe60:    0x0000000000000e3a    0x000000000000013c
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6c5eeb036` goes into `rcx`. This is the address of `Form_Lump`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff6c5eeb036`. `rip` was `0x7ff6c5dd148d` and is now `0x7ff6c5dd1494`. The instruction is 7 bytes long (`48 8d 0d a2 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 111, line 68: `lea rdx, [r13+8]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd1494 <main.main_Next+7>:    lea    rdx,[r13+0x8]
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd1498     <main.main_Next+11>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6d           6290029                cs     0x33               51
* rdx 0x6b2910           7022864                r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2908           7022856                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2900
0x5ffe60:    0x0000000000000e3a    0x000000000000013c
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r13` holds 7022856 (in hex `0x6b2908`). The result 7022864 (in hex `0x6b2910`) goes into `rdx`.
- **Registers:**  `rdx` was `0x10000` and is now `0x6b2910`. `rip` was `0x7ff6c5dd1494` and is now `0x7ff6c5dd1498`. The instruction is 4 bytes long (`49 8d 55 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 111, line 69: `mov r8d, [r13]`

*load the place of the lump*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd1498 <main.main_Next+11>:    mov    r8d,DWORD PTR [r13+0x0]
(gdb) x/4xb 0x6b2908
0x6b2908:    0x76    0x0f    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x22               34                   * r8  0xf76              3958                 * rip    0x7ff6c5dd149c     <main.main_Next+15>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x6b2910           7022864                r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2908           7022856                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2900
0x5ffe60:    0x0000000000000e3a    0x000000000000013c
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
(gdb) x/4xb 0x6b2908
0x6b2908:    0x76    0x0f    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds 7022856 (in hex `0x6b2908`). It calculates `r13+0x0` and gets `0x6b2908`. It copies 4 bytes from the memory at `[r13]` into `r8d`. The number is 3958 (in hex `0xf76`). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. The memory at `[r13]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0xf76`. `rip` was `0x7ff6c5dd1498` and is now `0x7ff6c5dd149c`. The instruction is 4 bytes long (`45 8b 45 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x6b2908`: `76 0f 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 3958 (in hex `0xf76`).

#### Step 61 of 111, line 70: `mov r9d, [r13+4]`

*load its size*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd149c <main.main_Next+15>:    mov    r9d,DWORD PTR [r13+0x4]
(gdb) x/4xb 0x6b290c
0x6b290c:    0x7c    0x05    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0xf76              3958                 * rip    0x7ff6c5dd14a0     <main.main_Next+19>
  rbx 0x6b0ad0           7015120              * r9  0x57c              1404                   eflags 0x206              [ PF IF ]
  rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x6b2910           7022864                r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2908           7022856                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2900
0x5ffe60:    0x0000000000000e3a    0x000000000000013c
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
(gdb) x/4xb 0x6b290c
0x6b290c:    0x7c    0x05    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds 7022856 (in hex `0x6b2908`). It calculates `r13+0x4` and gets `0x6b290c`. It copies 4 bytes from the memory at `[r13+4]` into `r9d`. The number is 1404 (in hex `0x57c`). Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. The memory at `[r13+4]` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0x57c`. `rip` was `0x7ff6c5dd149c` and is now `0x7ff6c5dd14a0`. The instruction is 4 bytes long (`45 8b 4d 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x6b290c`: `7c 05 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 1404 (in hex `0x57c`).

#### Step 62 of 111, line 71: `call printf`

*show the lump*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14a0 <main.main_Next+19>:    call   0x7ff6c5ee9b90 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x22               34                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd14a5     <main.main_Next+24>
  rbx 0x6b0ad0           7015120              * r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6c           6290028                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2908           7022856                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2910
0x5ffe60:    0x0000000000000f76    0x000000000000057c
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 34 (in hex `0x22`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6c5eeb036` and is now `0x5ffda0`. `rdx` was `0x6b2910` and is now `0x10000`. `r8` was `0xf76` and is now `0x7ffffffffffffffc`. `r9` was `0x57c` and is now `0x2042`. `r10` was `0x5ffa6d` and is now `0x5ffa6c`. `rip` was `0x7ff6c5dd14a0` and is now `0x7ff6c5dd14a5`. The instruction is 5 bytes long (`e8 eb 86 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 63 of 111, line 72: `add r13, 16`

*go to the next entry*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14a5 <main.main_Next+24>:    add    r13,0x10
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd14a9     <main.main_Next+28>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3f               63                   * r13 0x6b2918           7022872                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2910
0x5ffe60:    0x0000000000000f76    0x000000000000057c
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `r13` held 7022856 (in hex `0x6b2908`). The processor calculates 7022856 + 16 = 7022872 and puts the result into `r13`.
- **Registers:**  `r13` was `0x6b2908` and is now `0x6b2918`. `rip` was `0x7ff6c5dd14a5` and is now `0x7ff6c5dd14a9`. The instruction is 4 bytes long (`49 83 c5 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 111, line 73: `dec r12d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14a9 <main.main_Next+28>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd14ac     <main.main_Next+31>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x5                5                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2918           7022872                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2910
0x5ffe60:    0x0000000000000f76    0x000000000000057c
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `r12d` held `6`. `dec` subtracts 1, and now it holds `5`.
- **Registers:**  `r12` was `0x6` and is now `0x5`. `rip` was `0x7ff6c5dd14a9` and is now `0x7ff6c5dd14ac`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 111, line 74: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14ac <main.main_Next+31>:    jne    0x7ff6c5dd148d <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd148d     <main.main_Next>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2918           7022872                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2910
0x5ffe60:    0x0000000000000f76    0x000000000000057c
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6c5dd14ac` and is now `0x7ff6c5dd148d`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 111, line 67: `lea rcx, [Form_Lump]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd148d <main.main_Next>:    lea    rcx,[rip+0x119ba2]        # 0x7ff6c5eeb036 <Form_Lump>
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd1494     <main.main_Next+7>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2918           7022872                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2910
0x5ffe60:    0x0000000000000f76    0x000000000000057c
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6c5eeb036` goes into `rcx`. This is the address of `Form_Lump`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff6c5eeb036`. `rip` was `0x7ff6c5dd148d` and is now `0x7ff6c5dd1494`. The instruction is 7 bytes long (`48 8d 0d a2 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 111, line 68: `lea rdx, [r13+8]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd1494 <main.main_Next+7>:    lea    rdx,[r13+0x8]
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd1498     <main.main_Next+11>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6c           6290028                cs     0x33               51
* rdx 0x6b2920           7022880                r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2918           7022872                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2910
0x5ffe60:    0x0000000000000f76    0x000000000000057c
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r13` holds 7022872 (in hex `0x6b2918`). The result 7022880 (in hex `0x6b2920`) goes into `rdx`.
- **Registers:**  `rdx` was `0x10000` and is now `0x6b2920`. `rip` was `0x7ff6c5dd1494` and is now `0x7ff6c5dd1498`. The instruction is 4 bytes long (`49 8d 55 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 111, line 69: `mov r8d, [r13]`

*load the place of the lump*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd1498 <main.main_Next+11>:    mov    r8d,DWORD PTR [r13+0x0]
(gdb) x/4xb 0x6b2918
0x6b2918:    0xf2    0x14    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x22               34                   * r8  0x14f2             5362                 * rip    0x7ff6c5dd149c     <main.main_Next+15>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x6b2920           7022880                r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2918           7022872                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2910
0x5ffe60:    0x0000000000000f76    0x000000000000057c
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
(gdb) x/4xb 0x6b2918
0x6b2918:    0xf2    0x14    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds 7022872 (in hex `0x6b2918`). It calculates `r13+0x0` and gets `0x6b2918`. It copies 4 bytes from the memory at `[r13]` into `r8d`. The number is 5362 (in hex `0x14f2`). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. The memory at `[r13]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x14f2`. `rip` was `0x7ff6c5dd1498` and is now `0x7ff6c5dd149c`. The instruction is 4 bytes long (`45 8b 45 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x6b2918`: `f2 14 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 5362 (in hex `0x14f2`).

#### Step 69 of 111, line 70: `mov r9d, [r13+4]`

*load its size*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd149c <main.main_Next+15>:    mov    r9d,DWORD PTR [r13+0x4]
(gdb) x/4xb 0x6b291c
0x6b291c:    0x88    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x14f2             5362                 * rip    0x7ff6c5dd14a0     <main.main_Next+19>
  rbx 0x6b0ad0           7015120              * r9  0x88               136                    eflags 0x206              [ PF IF ]
  rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x6b2920           7022880                r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2918           7022872                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2910
0x5ffe60:    0x0000000000000f76    0x000000000000057c
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
(gdb) x/4xb 0x6b291c
0x6b291c:    0x88    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds 7022872 (in hex `0x6b2918`). It calculates `r13+0x4` and gets `0x6b291c`. It copies 4 bytes from the memory at `[r13+4]` into `r9d`. The number is 136 (in hex `0x88`). Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. The memory at `[r13+4]` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0x88`. `rip` was `0x7ff6c5dd149c` and is now `0x7ff6c5dd14a0`. The instruction is 4 bytes long (`45 8b 4d 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x6b291c`: `88 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 136 (in hex `0x88`).

#### Step 70 of 111, line 71: `call printf`

*show the lump*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14a0 <main.main_Next+19>:    call   0x7ff6c5ee9b90 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x22               34                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd14a5     <main.main_Next+24>
  rbx 0x6b0ad0           7015120              * r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6d           6290029                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2918           7022872                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2920
0x5ffe60:    0x00000000000014f2    0x0000000000000088
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 34 (in hex `0x22`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6c5eeb036` and is now `0x5ffda0`. `rdx` was `0x6b2920` and is now `0x10000`. `r8` was `0x14f2` and is now `0x7ffffffffffffffc`. `r9` was `0x88` and is now `0x2042`. `r10` was `0x5ffa6c` and is now `0x5ffa6d`. `rip` was `0x7ff6c5dd14a0` and is now `0x7ff6c5dd14a5`. The instruction is 5 bytes long (`e8 eb 86 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 71 of 111, line 72: `add r13, 16`

*go to the next entry*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14a5 <main.main_Next+24>:    add    r13,0x10
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd14a9     <main.main_Next+28>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3f               63                   * r13 0x6b2928           7022888                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2920
0x5ffe60:    0x00000000000014f2    0x0000000000000088
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `r13` held 7022872 (in hex `0x6b2918`). The processor calculates 7022872 + 16 = 7022888 and puts the result into `r13`.
- **Registers:**  `r13` was `0x6b2918` and is now `0x6b2928`. `rip` was `0x7ff6c5dd14a5` and is now `0x7ff6c5dd14a9`. The instruction is 4 bytes long (`49 83 c5 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 111, line 73: `dec r12d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14a9 <main.main_Next+28>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd14ac     <main.main_Next+31>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x4                4                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2928           7022888                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2920
0x5ffe60:    0x00000000000014f2    0x0000000000000088
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `r12d` held `5`. `dec` subtracts 1, and now it holds `4`.
- **Registers:**  `r12` was `0x5` and is now `0x4`. `rip` was `0x7ff6c5dd14a9` and is now `0x7ff6c5dd14ac`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 111, line 74: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14ac <main.main_Next+31>:    jne    0x7ff6c5dd148d <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd148d     <main.main_Next>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2928           7022888                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2920
0x5ffe60:    0x00000000000014f2    0x0000000000000088
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6c5dd14ac` and is now `0x7ff6c5dd148d`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 111, line 67: `lea rcx, [Form_Lump]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd148d <main.main_Next>:    lea    rcx,[rip+0x119ba2]        # 0x7ff6c5eeb036 <Form_Lump>
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd1494     <main.main_Next+7>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2928           7022888                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2920
0x5ffe60:    0x00000000000014f2    0x0000000000000088
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6c5eeb036` goes into `rcx`. This is the address of `Form_Lump`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff6c5eeb036`. `rip` was `0x7ff6c5dd148d` and is now `0x7ff6c5dd1494`. The instruction is 7 bytes long (`48 8d 0d a2 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 111, line 68: `lea rdx, [r13+8]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd1494 <main.main_Next+7>:    lea    rdx,[r13+0x8]
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd1498     <main.main_Next+11>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6d           6290029                cs     0x33               51
* rdx 0x6b2930           7022896                r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2928           7022888                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2920
0x5ffe60:    0x00000000000014f2    0x0000000000000088
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r13` holds 7022888 (in hex `0x6b2928`). The result 7022896 (in hex `0x6b2930`) goes into `rdx`.
- **Registers:**  `rdx` was `0x10000` and is now `0x6b2930`. `rip` was `0x7ff6c5dd1494` and is now `0x7ff6c5dd1498`. The instruction is 4 bytes long (`49 8d 55 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 111, line 69: `mov r8d, [r13]`

*load the place of the lump*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd1498 <main.main_Next+11>:    mov    r8d,DWORD PTR [r13+0x0]
(gdb) x/4xb 0x6b2928
0x6b2928:    0x7a    0x15    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x22               34                   * r8  0x157a             5498                 * rip    0x7ff6c5dd149c     <main.main_Next+15>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x6b2930           7022896                r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2928           7022888                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2920
0x5ffe60:    0x00000000000014f2    0x0000000000000088
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
(gdb) x/4xb 0x6b2928
0x6b2928:    0x7a    0x15    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds 7022888 (in hex `0x6b2928`). It calculates `r13+0x0` and gets `0x6b2928`. It copies 4 bytes from the memory at `[r13]` into `r8d`. The number is 5498 (in hex `0x157a`). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. The memory at `[r13]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x157a`. `rip` was `0x7ff6c5dd1498` and is now `0x7ff6c5dd149c`. The instruction is 4 bytes long (`45 8b 45 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x6b2928`: `7a 15 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 5498 (in hex `0x157a`).

#### Step 77 of 111, line 70: `mov r9d, [r13+4]`

*load its size*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd149c <main.main_Next+15>:    mov    r9d,DWORD PTR [r13+0x4]
(gdb) x/4xb 0x6b292c
0x6b292c:    0x9c    0x03    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x157a             5498                 * rip    0x7ff6c5dd14a0     <main.main_Next+19>
  rbx 0x6b0ad0           7015120              * r9  0x39c              924                    eflags 0x202              [ IF ]
  rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x6b2930           7022896                r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2928           7022888                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2920
0x5ffe60:    0x00000000000014f2    0x0000000000000088
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
(gdb) x/4xb 0x6b292c
0x6b292c:    0x9c    0x03    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds 7022888 (in hex `0x6b2928`). It calculates `r13+0x4` and gets `0x6b292c`. It copies 4 bytes from the memory at `[r13+4]` into `r9d`. The number is 924 (in hex `0x39c`). Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. The memory at `[r13+4]` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0x39c`. `rip` was `0x7ff6c5dd149c` and is now `0x7ff6c5dd14a0`. The instruction is 4 bytes long (`45 8b 4d 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x6b292c`: `9c 03 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 924 (in hex `0x39c`).

#### Step 78 of 111, line 71: `call printf`

*show the lump*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14a0 <main.main_Next+19>:    call   0x7ff6c5ee9b90 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x22               34                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd14a5     <main.main_Next+24>
  rbx 0x6b0ad0           7015120              * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2928           7022888                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2930
0x5ffe60:    0x000000000000157a    0x000000000000039c
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 34 (in hex `0x22`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6c5eeb036` and is now `0x5ffda0`. `rdx` was `0x6b2930` and is now `0x10000`. `r8` was `0x157a` and is now `0x7ffffffffffffffc`. `r9` was `0x39c` and is now `0x2042`. `rip` was `0x7ff6c5dd14a0` and is now `0x7ff6c5dd14a5`. The instruction is 5 bytes long (`e8 eb 86 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 79 of 111, line 72: `add r13, 16`

*go to the next entry*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14a5 <main.main_Next+24>:    add    r13,0x10
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd14a9     <main.main_Next+28>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3f               63                   * r13 0x6b2938           7022904                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2930
0x5ffe60:    0x000000000000157a    0x000000000000039c
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `r13` held 7022888 (in hex `0x6b2928`). The processor calculates 7022888 + 16 = 7022904 and puts the result into `r13`.
- **Registers:**  `r13` was `0x6b2928` and is now `0x6b2938`. `rip` was `0x7ff6c5dd14a5` and is now `0x7ff6c5dd14a9`. The instruction is 4 bytes long (`49 83 c5 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 111, line 73: `dec r12d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14a9 <main.main_Next+28>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd14ac     <main.main_Next+31>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x3                3                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2938           7022904                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2930
0x5ffe60:    0x000000000000157a    0x000000000000039c
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `r12d` held `4`. `dec` subtracts 1, and now it holds `3`.
- **Registers:**  `r12` was `0x4` and is now `0x3`. `rip` was `0x7ff6c5dd14a9` and is now `0x7ff6c5dd14ac`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 111, line 74: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14ac <main.main_Next+31>:    jne    0x7ff6c5dd148d <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd148d     <main.main_Next>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2938           7022904                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2930
0x5ffe60:    0x000000000000157a    0x000000000000039c
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6c5dd14ac` and is now `0x7ff6c5dd148d`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 111, line 67: `lea rcx, [Form_Lump]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd148d <main.main_Next>:    lea    rcx,[rip+0x119ba2]        # 0x7ff6c5eeb036 <Form_Lump>
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd1494     <main.main_Next+7>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2938           7022904                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2930
0x5ffe60:    0x000000000000157a    0x000000000000039c
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6c5eeb036` goes into `rcx`. This is the address of `Form_Lump`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff6c5eeb036`. `rip` was `0x7ff6c5dd148d` and is now `0x7ff6c5dd1494`. The instruction is 7 bytes long (`48 8d 0d a2 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 111, line 68: `lea rdx, [r13+8]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd1494 <main.main_Next+7>:    lea    rdx,[r13+0x8]
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd1498     <main.main_Next+11>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6d           6290029                cs     0x33               51
* rdx 0x6b2940           7022912                r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2938           7022904                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2930
0x5ffe60:    0x000000000000157a    0x000000000000039c
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r13` holds 7022904 (in hex `0x6b2938`). The result 7022912 (in hex `0x6b2940`) goes into `rdx`.
- **Registers:**  `rdx` was `0x10000` and is now `0x6b2940`. `rip` was `0x7ff6c5dd1494` and is now `0x7ff6c5dd1498`. The instruction is 4 bytes long (`49 8d 55 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 111, line 69: `mov r8d, [r13]`

*load the place of the lump*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd1498 <main.main_Next+11>:    mov    r8d,DWORD PTR [r13+0x0]
(gdb) x/4xb 0x6b2938
0x6b2938:    0x16    0x19    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x22               34                   * r8  0x1916             6422                 * rip    0x7ff6c5dd149c     <main.main_Next+15>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x6b2940           7022912                r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2938           7022904                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2930
0x5ffe60:    0x000000000000157a    0x000000000000039c
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
(gdb) x/4xb 0x6b2938
0x6b2938:    0x16    0x19    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds 7022904 (in hex `0x6b2938`). It calculates `r13+0x0` and gets `0x6b2938`. It copies 4 bytes from the memory at `[r13]` into `r8d`. The number is 6422 (in hex `0x1916`). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. The memory at `[r13]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x1916`. `rip` was `0x7ff6c5dd1498` and is now `0x7ff6c5dd149c`. The instruction is 4 bytes long (`45 8b 45 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x6b2938`: `16 19 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 6422 (in hex `0x1916`).

#### Step 85 of 111, line 70: `mov r9d, [r13+4]`

*load its size*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd149c <main.main_Next+15>:    mov    r9d,DWORD PTR [r13+0x4]
(gdb) x/4xb 0x6b293c
0x6b293c:    0xa0    0x01    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x1916             6422                 * rip    0x7ff6c5dd14a0     <main.main_Next+19>
  rbx 0x6b0ad0           7015120              * r9  0x1a0              416                    eflags 0x206              [ PF IF ]
  rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x6b2940           7022912                r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2938           7022904                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2930
0x5ffe60:    0x000000000000157a    0x000000000000039c
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
(gdb) x/4xb 0x6b293c
0x6b293c:    0xa0    0x01    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds 7022904 (in hex `0x6b2938`). It calculates `r13+0x4` and gets `0x6b293c`. It copies 4 bytes from the memory at `[r13+4]` into `r9d`. The number is 416 (in hex `0x1a0`). Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. The memory at `[r13+4]` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0x1a0`. `rip` was `0x7ff6c5dd149c` and is now `0x7ff6c5dd14a0`. The instruction is 4 bytes long (`45 8b 4d 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x6b293c`: `a0 01 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 416 (in hex `0x1a0`).

#### Step 86 of 111, line 71: `call printf`

*show the lump*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14a0 <main.main_Next+19>:    call   0x7ff6c5ee9b90 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x22               34                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd14a5     <main.main_Next+24>
  rbx 0x6b0ad0           7015120              * r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2938           7022904                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2940
0x5ffe60:    0x0000000000001916    0x00000000000001a0
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 34 (in hex `0x22`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6c5eeb036` and is now `0x5ffda0`. `rdx` was `0x6b2940` and is now `0x10000`. `r8` was `0x1916` and is now `0x7ffffffffffffffc`. `r9` was `0x1a0` and is now `0x2042`. `rip` was `0x7ff6c5dd14a0` and is now `0x7ff6c5dd14a5`. The instruction is 5 bytes long (`e8 eb 86 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 87 of 111, line 72: `add r13, 16`

*go to the next entry*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14a5 <main.main_Next+24>:    add    r13,0x10
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd14a9     <main.main_Next+28>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3f               63                   * r13 0x6b2948           7022920                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2940
0x5ffe60:    0x0000000000001916    0x00000000000001a0
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `r13` held 7022904 (in hex `0x6b2938`). The processor calculates 7022904 + 16 = 7022920 and puts the result into `r13`.
- **Registers:**  `r13` was `0x6b2938` and is now `0x6b2948`. `rip` was `0x7ff6c5dd14a5` and is now `0x7ff6c5dd14a9`. The instruction is 4 bytes long (`49 83 c5 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 111, line 73: `dec r12d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14a9 <main.main_Next+28>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd14ac     <main.main_Next+31>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x2                2                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2948           7022920                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2940
0x5ffe60:    0x0000000000001916    0x00000000000001a0
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `r12d` held `3`. `dec` subtracts 1, and now it holds `2`.
- **Registers:**  `r12` was `0x3` and is now `0x2`. `rip` was `0x7ff6c5dd14a9` and is now `0x7ff6c5dd14ac`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 111, line 74: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14ac <main.main_Next+31>:    jne    0x7ff6c5dd148d <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd148d     <main.main_Next>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2948           7022920                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2940
0x5ffe60:    0x0000000000001916    0x00000000000001a0
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6c5dd14ac` and is now `0x7ff6c5dd148d`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 111, line 67: `lea rcx, [Form_Lump]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd148d <main.main_Next>:    lea    rcx,[rip+0x119ba2]        # 0x7ff6c5eeb036 <Form_Lump>
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd1494     <main.main_Next+7>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2948           7022920                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2940
0x5ffe60:    0x0000000000001916    0x00000000000001a0
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6c5eeb036` goes into `rcx`. This is the address of `Form_Lump`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff6c5eeb036`. `rip` was `0x7ff6c5dd148d` and is now `0x7ff6c5dd1494`. The instruction is 7 bytes long (`48 8d 0d a2 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 111, line 68: `lea rdx, [r13+8]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd1494 <main.main_Next+7>:    lea    rdx,[r13+0x8]
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd1498     <main.main_Next+11>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6d           6290029                cs     0x33               51
* rdx 0x6b2950           7022928                r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2948           7022920                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2940
0x5ffe60:    0x0000000000001916    0x00000000000001a0
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r13` holds 7022920 (in hex `0x6b2948`). The result 7022928 (in hex `0x6b2950`) goes into `rdx`.
- **Registers:**  `rdx` was `0x10000` and is now `0x6b2950`. `rip` was `0x7ff6c5dd1494` and is now `0x7ff6c5dd1498`. The instruction is 4 bytes long (`49 8d 55 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 111, line 69: `mov r8d, [r13]`

*load the place of the lump*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd1498 <main.main_Next+11>:    mov    r8d,DWORD PTR [r13+0x0]
(gdb) x/4xb 0x6b2948
0x6b2948:    0xb6    0x1a    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x22               34                   * r8  0x1ab6             6838                 * rip    0x7ff6c5dd149c     <main.main_Next+15>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x6b2950           7022928                r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2948           7022920                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2940
0x5ffe60:    0x0000000000001916    0x00000000000001a0
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
(gdb) x/4xb 0x6b2948
0x6b2948:    0xb6    0x1a    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds 7022920 (in hex `0x6b2948`). It calculates `r13+0x0` and gets `0x6b2948`. It copies 4 bytes from the memory at `[r13]` into `r8d`. The number is 6838 (in hex `0x1ab6`). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. The memory at `[r13]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x1ab6`. `rip` was `0x7ff6c5dd1498` and is now `0x7ff6c5dd149c`. The instruction is 4 bytes long (`45 8b 45 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x6b2948`: `b6 1a 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 6838 (in hex `0x1ab6`).

#### Step 93 of 111, line 70: `mov r9d, [r13+4]`

*load its size*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd149c <main.main_Next+15>:    mov    r9d,DWORD PTR [r13+0x4]
(gdb) x/4xb 0x6b294c
0x6b294c:    0x20    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x1ab6             6838                 * rip    0x7ff6c5dd14a0     <main.main_Next+19>
  rbx 0x6b0ad0           7015120              * r9  0x20               32                     eflags 0x202              [ IF ]
  rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x6b2950           7022928                r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2948           7022920                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2940
0x5ffe60:    0x0000000000001916    0x00000000000001a0
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
(gdb) x/4xb 0x6b294c
0x6b294c:    0x20    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds 7022920 (in hex `0x6b2948`). It calculates `r13+0x4` and gets `0x6b294c`. It copies 4 bytes from the memory at `[r13+4]` into `r9d`. The number is 32 (in hex `0x20`). Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. The memory at `[r13+4]` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0x20`. `rip` was `0x7ff6c5dd149c` and is now `0x7ff6c5dd14a0`. The instruction is 4 bytes long (`45 8b 4d 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x6b294c`: `20 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 32 (in hex `0x20`).

#### Step 94 of 111, line 71: `call printf`

*show the lump*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14a0 <main.main_Next+19>:    call   0x7ff6c5ee9b90 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x22               34                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd14a5     <main.main_Next+24>
  rbx 0x6b0ad0           7015120              * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6e           6290030                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2948           7022920                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2950
0x5ffe60:    0x0000000000001ab6    0x0000000000000020
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 34 (in hex `0x22`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6c5eeb036` and is now `0x5ffda0`. `rdx` was `0x6b2950` and is now `0x10000`. `r8` was `0x1ab6` and is now `0x7ffffffffffffffc`. `r9` was `0x20` and is now `0x2042`. `r10` was `0x5ffa6d` and is now `0x5ffa6e`. `rip` was `0x7ff6c5dd14a0` and is now `0x7ff6c5dd14a5`. The instruction is 5 bytes long (`e8 eb 86 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 95 of 111, line 72: `add r13, 16`

*go to the next entry*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14a5 <main.main_Next+24>:    add    r13,0x10
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd14a9     <main.main_Next+28>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3f               63                   * r13 0x6b2958           7022936                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2950
0x5ffe60:    0x0000000000001ab6    0x0000000000000020
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `r13` held 7022920 (in hex `0x6b2948`). The processor calculates 7022920 + 16 = 7022936 and puts the result into `r13`.
- **Registers:**  `r13` was `0x6b2948` and is now `0x6b2958`. `rip` was `0x7ff6c5dd14a5` and is now `0x7ff6c5dd14a9`. The instruction is 4 bytes long (`49 83 c5 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 96 of 111, line 73: `dec r12d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14a9 <main.main_Next+28>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd14ac     <main.main_Next+31>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2958           7022936                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2950
0x5ffe60:    0x0000000000001ab6    0x0000000000000020
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `r12d` held `2`. `dec` subtracts 1, and now it holds `1`.
- **Registers:**  `r12` was `0x2` and is now `0x1`. `rip` was `0x7ff6c5dd14a9` and is now `0x7ff6c5dd14ac`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 97 of 111, line 74: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14ac <main.main_Next+31>:    jne    0x7ff6c5dd148d <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd148d     <main.main_Next>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2958           7022936                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2950
0x5ffe60:    0x0000000000001ab6    0x0000000000000020
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6c5dd14ac` and is now `0x7ff6c5dd148d`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 98 of 111, line 67: `lea rcx, [Form_Lump]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd148d <main.main_Next>:    lea    rcx,[rip+0x119ba2]        # 0x7ff6c5eeb036 <Form_Lump>
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd1494     <main.main_Next+7>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2958           7022936                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2950
0x5ffe60:    0x0000000000001ab6    0x0000000000000020
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6c5eeb036` goes into `rcx`. This is the address of `Form_Lump`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff6c5eeb036`. `rip` was `0x7ff6c5dd148d` and is now `0x7ff6c5dd1494`. The instruction is 7 bytes long (`48 8d 0d a2 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 99 of 111, line 68: `lea rdx, [r13+8]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd1494 <main.main_Next+7>:    lea    rdx,[r13+0x8]
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd1498     <main.main_Next+11>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6e           6290030                cs     0x33               51
* rdx 0x6b2960           7022944                r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2958           7022936                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2950
0x5ffe60:    0x0000000000001ab6    0x0000000000000020
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r13` holds 7022936 (in hex `0x6b2958`). The result 7022944 (in hex `0x6b2960`) goes into `rdx`.
- **Registers:**  `rdx` was `0x10000` and is now `0x6b2960`. `rip` was `0x7ff6c5dd1494` and is now `0x7ff6c5dd1498`. The instruction is 4 bytes long (`49 8d 55 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 100 of 111, line 69: `mov r8d, [r13]`

*load the place of the lump*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd1498 <main.main_Next+11>:    mov    r8d,DWORD PTR [r13+0x0]
(gdb) x/4xb 0x6b2958
0x6b2958:    0xd6    0x1a    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x22               34                   * r8  0x1ad6             6870                 * rip    0x7ff6c5dd149c     <main.main_Next+15>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x6b2960           7022944                r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2958           7022936                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2950
0x5ffe60:    0x0000000000001ab6    0x0000000000000020
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
(gdb) x/4xb 0x6b2958
0x6b2958:    0xd6    0x1a    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds 7022936 (in hex `0x6b2958`). It calculates `r13+0x0` and gets `0x6b2958`. It copies 4 bytes from the memory at `[r13]` into `r8d`. The number is 6870 (in hex `0x1ad6`). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. The memory at `[r13]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x1ad6`. `rip` was `0x7ff6c5dd1498` and is now `0x7ff6c5dd149c`. The instruction is 4 bytes long (`45 8b 45 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x6b2958`: `d6 1a 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 6870 (in hex `0x1ad6`).

#### Step 101 of 111, line 70: `mov r9d, [r13+4]`

*load its size*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd149c <main.main_Next+15>:    mov    r9d,DWORD PTR [r13+0x4]
(gdb) x/4xb 0x6b295c
0x6b295c:    0x12    0x03    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x1ad6             6870                 * rip    0x7ff6c5dd14a0     <main.main_Next+19>
  rbx 0x6b0ad0           7015120              * r9  0x312              786                    eflags 0x202              [ IF ]
  rcx 0x7ff6c5eeb036     140697859436598        r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x6b2960           7022944                r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2958           7022936                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2950
0x5ffe60:    0x0000000000001ab6    0x0000000000000020
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
(gdb) x/4xb 0x6b295c
0x6b295c:    0x12    0x03    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds 7022936 (in hex `0x6b2958`). It calculates `r13+0x4` and gets `0x6b295c`. It copies 4 bytes from the memory at `[r13+4]` into `r9d`. The number is 786 (in hex `0x312`). Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. The memory at `[r13+4]` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0x312`. `rip` was `0x7ff6c5dd149c` and is now `0x7ff6c5dd14a0`. The instruction is 4 bytes long (`45 8b 4d 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x6b295c`: `12 03 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 786 (in hex `0x312`).

#### Step 102 of 111, line 71: `call printf`

*show the lump*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14a0 <main.main_Next+19>:    call   0x7ff6c5ee9b90 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x22               34                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd14a5     <main.main_Next+24>
  rbx 0x6b0ad0           7015120              * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6d           6290029                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2958           7022936                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2960
0x5ffe60:    0x0000000000001ad6    0x0000000000000312
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 34 (in hex `0x22`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6c5eeb036` and is now `0x5ffda0`. `rdx` was `0x6b2960` and is now `0x10000`. `r8` was `0x1ad6` and is now `0x7ffffffffffffffc`. `r9` was `0x312` and is now `0x2042`. `r10` was `0x5ffa6e` and is now `0x5ffa6d`. `rip` was `0x7ff6c5dd14a0` and is now `0x7ff6c5dd14a5`. The instruction is 5 bytes long (`e8 eb 86 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 103 of 111, line 72: `add r13, 16`

*go to the next entry*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14a5 <main.main_Next+24>:    add    r13,0x10
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd14a9     <main.main_Next+28>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                   * r13 0x6b2968           7022952                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2960
0x5ffe60:    0x0000000000001ad6    0x0000000000000312
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `r13` held 7022936 (in hex `0x6b2958`). The processor calculates 7022936 + 16 = 7022952 and puts the result into `r13`.
- **Registers:**  `r13` was `0x6b2958` and is now `0x6b2968`. `rip` was `0x7ff6c5dd14a5` and is now `0x7ff6c5dd14a9`. The instruction is 4 bytes long (`49 83 c5 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 104 of 111, line 73: `dec r12d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14a9 <main.main_Next+28>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd14ac     <main.main_Next+31>
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x0                0                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2968           7022952                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2960
0x5ffe60:    0x0000000000001ad6    0x0000000000000312
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** `r12d` held `1`. `dec` subtracts 1, and now it holds `0`.
- **Registers:**  `r12` was `0x1` and is now `0x0`. `rip` was `0x7ff6c5dd14a9` and is now `0x7ff6c5dd14ac`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 105 of 111, line 74: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14ac <main.main_Next+31>:    jne    0x7ff6c5dd148d <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd14ae     <main.main_Pop_Regi…
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2968           7022952                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2960
0x5ffe60:    0x0000000000001ad6    0x0000000000000312
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6c5dd14ac` and is now `0x7ff6c5dd14ae`. The instruction is 2 bytes long (`75 df`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 106 of 111, line 76: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14ae <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd14b0     <main.main_Pop_Regi…
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2968           7022952                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c6163490    0x00000000006b2960
0x5ffe60:    0x0000000000001ad6    0x0000000000000312
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 34 (in hex `0x22`).
- **Registers:**  `rax` was `0x22` and is now `0x0`. `rip` was `0x7ff6c5dd14ae` and is now `0x7ff6c5dd14b0`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 107 of 111, line 77: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14b0 <main.main_Pop_Registers+2>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd14b4     <main.main_Pop_Regi…
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6b2968           7022952                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe70           0x5ffe70               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe70:    0x000000000069e360    0x0000000000000001
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6c5ee80c0
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 32 = 6291056 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe70`. `rip` was `0x7ff6c5dd14b0` and is now `0x7ff6c5dd14b4`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 108 of 111, line 78: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14b4 <main.main_Pop_Registers+6>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd14b6     <main.main_Pop_Regi…
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3f               63                   * r13 0x69e360           6939488                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff6c6163490
0x5ffe88:    0x00007ff6c5dd10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6c5ee80c0    0x00000000005ffedc
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: 6939488 (in hex `0x69e360`). Then `rsp` becomes 8 larger: `0x5ffe70` becomes `0x5ffe78`.
- **Registers:**  `rsp` was `0x5ffe70` and is now `0x5ffe78`. `r13` was `0x6b2968` and is now `0x69e360`. `rip` was `0x7ff6c5dd14b4` and is now `0x7ff6c5dd14b6`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe70`. There stood `60 e3 69 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 109 of 111, line 79: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14b6 <main.main_Pop_Registers+8>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd14b8     <main.main_Pop_Regi…
  rbx 0x6b0ad0           7015120                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x69e360           6939488                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff6c6163490    0x00007ff6c5dd10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6c5ee80c0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe78` becomes `0x5ffe80`.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe80`. `r12` was `0x0` and is now `0x1`. `rip` was `0x7ff6c5dd14b6` and is now `0x7ff6c5dd14b8`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe78`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 110 of 111, line 80: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14b8 <main.main_Pop_Registers+10>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd14b9     <main.main_Pop_Regi…
* rbx 0x7ff6c6163490     140697862026384        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x69e360           6939488                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6c5dd10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6c5ee80c0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff6c6163490`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x6b0ad0` and is now `0x7ff6c6163490`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff6c5dd14b8` and is now `0x7ff6c5dd14b9`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `90 34 16 c6 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 111 of 111, line 81: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff6c5dd14b9 <main.main_Pop_Registers+11>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5dd10c9     <__tmainCRTStartup+…
  rbx 0x7ff6c6163490     140697862026384        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x69e360           6939488                es     0x2b               43
  rbp 0x7ff6c6163498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x69def0           6938352                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6c5ee80c0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6c5dd10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff6c5dd14b9` and is now `0x7ff6c5dd10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 dd c5 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## More Programs

The extra book [54-wad.pdf](../textbook/steps/54-wad.pdf) shows the steps of the other programs of this chapter, too: `broken` (15), `fixed` (19), `kinds` (96), `largest` (33), `make` (31).

[Back to Week 77](WEEK077.md)
