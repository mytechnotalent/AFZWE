# Week 104a: Every Line and Every Step in GDB

This is the second notebook of [Week 104](WEEK104.md), *Testing the Map in Your Own Engine: The Last Step, and the First*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `check.asm`: the source code

```nasm
;
; FILE: check.asm
;
; DESCRIPTION:
; Looks for three mistakes on a map.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Line_List                                                ; all lines of the map
extern Load_Map                                                 ; loads all lists of a map
extern Place_List                                               ; all things that the map asks for
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
File_Map:
  db        "../72-items/my_map.wad", 0                         ; our map, if no other one is named
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
Known:
  dd        0, 1, 31, 62, 11                                    ; actions of our engine
Known_End:
Form_Start:
  db        "starts of the player  %d", 10, 0                   ; it should be 1
Form_Exit:
  db        "exits                 %d", 10, 0                   ; at least 1
Form_Strange:
  db        "unknown actions       %d", 10, 0                   ; it should be 0
Form_Fault:
  db        "This file has no MAP01.", 10, 0                    ; what is wrong

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Counts starts, exits and unknown actions.
;
; @details The name of a WAD may follow the name of the program.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       r12, [File_Map]                                     ; expect our own map
  cmp       ecx, 2                                              ; was a file named?
  jb        .main_Open                                          ; branch if not
  mov       r12, [rdx+8]                                        ; load its name
.main_Open:
  mov       rcx, r12                                            ; load the name of the file
  call      Add_Wad                                             ; load it
  lea       rcx, [Name_Of_Map]                                  ; load the name of the map
  call      Load_Map                                            ; load all lists
  test      eax, eax                                            ; did it work?
  jz        .main_Fault                                         ; branch if not
  xor       ebx, ebx                                            ; no start so far
  mov       r10, [Place_List+List.items]                        ; begin with the first thing
  mov       r11d, [Place_List+List.count]                       ; load the number of things
.main_Thing:
  cmp       dword [r10+Place.type], 1                           ; is it the start of the player?
  sete      al                                                  ; 1 if it is
  movzx     eax, al                                             ; make it 32 bits wide
  add       ebx, eax                                            ; count it
  add       r10, Place_size                                     ; go to the next thing
  dec       r11d                                                ; one less to do
  jnz       .main_Thing                                         ; repeat for all
  lea       rcx, [Form_Start]                                   ; load address of the line
  mov       edx, ebx                                            ; load the number
  call      printf                                              ; show the line
  xor       ebx, ebx                                            ; no exit so far
  xor       r12d, r12d                                          ; nothing strange so far
  mov       r10, [Line_List+List.items]                         ; begin with the first line
  mov       r11d, [Line_List+List.count]                        ; load the number of lines
.main_Line:
  mov       eax, [r10+Line.action]                              ; load its action
  cmp       eax, 11                                             ; is it the exit?
  jne       .main_Look                                          ; branch if not
  inc       ebx                                                 ; count it
.main_Look:
  lea       r8, [Known]                                         ; begin with the first action
  lea       r9, [Known_End]                                     ; load address behind the last one
.main_Compare:
  cmp       [r8], eax                                           ; is it this one?
  je        .main_Next                                          ; branch if it is
  add       r8, 4                                               ; go to the next action
  cmp       r8, r9                                              ; compare with the end
  jb        .main_Compare                                       ; repeat for all
  inc       r12d                                                ; nobody knows it
.main_Next:
  add       r10, Line_size                                      ; go to the next line
  dec       r11d                                                ; one less to do
  jnz       .main_Line                                          ; repeat for all
  lea       rcx, [Form_Exit]                                    ; load address of the line
  mov       edx, ebx                                            ; load the number
  call      printf                                              ; show the line
  lea       rcx, [Form_Strange]                                 ; load address of the line
  mov       edx, r12d                                           ; load the number
  call      printf                                              ; show the line
  jmp       .main_Pop_Registers                                 ; done
.main_Fault:
  lea       rcx, [Form_Fault]                                   ; load address of the text
  call      printf                                              ; say what is wrong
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
| 14       | `%include "engine.inc"`               | It puts the text of the file "engine.inc" here, as if you had typed it. |
| 16       | `extern Add_Wad`                      | `Add_Wad` is not in this file. The linker finds it in another file. |
| 17       | `extern Line_List`                    | `Line_List` is not in this file. The linker finds it in a library. |
| 18       | `extern Load_Map`                     | `Load_Map` is not in this file. The linker finds it in another file. |
| 19       | `extern Place_List`                   | `Place_List` is not in this file. The linker finds it in a library. |
| 20       | `extern printf`                       | `printf` is not in this file. The linker finds it in a library. |
| 22       | `global main`                         | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 28       | `section .data`                       | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 29       | `File_Map:`                           | A name for the memory that follows. In the code, `File_Map` is the address of its first byte, and `[File_Map]` is what lies there. |
| 30       | `db "../72-items/my_map.wad", 0`      | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 31       | `Name_Of_Map:`                        | A name for the memory that follows. In the code, `Name_Of_Map` is the address of its first byte, and `[Name_Of_Map]` is what lies there. |
| 32       | `db "MAP01", 0`                       | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 33       | `Known:`                              | A name for the memory that follows. In the code, `Known` is the address of its first byte, and `[Known]` is what lies there. |
| 34       | `dd 0, 1, 31, 62, 11`                 | It writes 5 numbers into memory. `dd` means 4 bytes for each number. |
| 35       | `Known_End:`                          | A name for the memory that follows. In the code, `Known_End` is the address of its first byte, and `[Known_End]` is what lies there. |
| 36       | `Form_Start:`                         | A name for the memory that follows. In the code, `Form_Start` is the address of its first byte, and `[Form_Start]` is what lies there. |
| 37       | `db "starts of the player %d", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 38       | `Form_Exit:`                          | A name for the memory that follows. In the code, `Form_Exit` is the address of its first byte, and `[Form_Exit]` is what lies there. |
| 39       | `db "exits %d", 10, 0`                | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 40       | `Form_Strange:`                       | A name for the memory that follows. In the code, `Form_Strange` is the address of its first byte, and `[Form_Strange]` is what lies there. |
| 41       | `db "unknown actions %d", 10, 0`      | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 42       | `Form_Fault:`                         | A name for the memory that follows. In the code, `Form_Fault` is the address of its first byte, and `[Form_Fault]` is what lies there. |
| 43       | `db "This file has no MAP01.", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 49       | `section .text`                       | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 59       | `main:`                               | The function `main` begins here. What it does: Counts starts, exits and unknown actions. |
| 60       | `.main_Push_Registers:`               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 61       | `push rbx`                            | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 62       | `push r12`                            | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 63       | `sub rsp, 40`                         | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 64       | `lea r12, [File_Map]`                 | It works out the address of `File_Map` and puts this address into `r12`. It only calculates: it does not read the memory. No flag changes. |
| 65       | `cmp ecx, 2`                          | It compares the number in `ecx` (4 bytes) with the number 2. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 66       | `jb .main_Open`                       | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Open`. If no, it simply goes on with the next line. |
| 67       | `mov r12, [rdx+8]`                    | It goes to the memory at the address in `rdx` plus 8, reads 8 bytes and copies them into `r12`. The memory keeps its number. The old number in `r12` is gone. No flag changes. |
| 68       | `.main_Open:`                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Open`. |
| 69       | `mov rcx, r12`                        | It copies the number in `r12` into `rcx`. `r12` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 70       | `call Add_Wad`                        | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 71       | `lea rcx, [Name_Of_Map]`              | It works out the address of `Name_Of_Map` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 72       | `call Load_Map`                       | It calls the function `Load_Map`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Map`. When `Load_Map` is done, its `ret` comes back to the next line. What `Load_Map` does: Loads all lists of a map. |
| 73       | `test eax, eax`                       | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 74       | `jz .main_Fault`                      | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Fault`. If no, it simply goes on with the next line. |
| 75       | `xor ebx, ebx`                        | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 76       | `mov r10, [Place_List+List.items]`    | It goes to the memory at the address of `Place_List` plus the distance of the field `List.items`, reads 8 bytes and copies them into `r10`. The memory keeps its number. The old number in `r10` is gone. No flag changes. |
| 77       | `mov r11d, [Place_List+List.count]`   | It goes to the memory at the address of `Place_List` plus the distance of the field `List.count`, reads 4 bytes and copies them into `r11d`. The memory keeps its number. The old number in `r11d` is gone. Writing to `r11d` sets the upper half of `r11` to 0. No flag changes. |
| 78       | `.main_Thing:`                        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Thing`. |
| 79       | `cmp dword [r10+Place.type], 1`       | It compares the number in memory at the address in `r10` plus the distance of the field `Place.type` (4 bytes) with the number 1. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 80       | `sete al`                             | It writes 1 into `al` if both numbers were equal (ZF is 1), and 0 if not. No flag changes. |
| 81       | `movzx eax, al`                       | It copies the number in `al` (1 byte) into the larger register `eax`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 82       | `add ebx, eax`                        | It adds the number in `eax` to `ebx` (4 bytes). The sum stays in `ebx`. Writing to `ebx` sets the upper half of `rbx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 83       | `add r10, Place_size`                 | It adds the number `Place_size` (the bytes of one whole `Place`) to `r10` (8 bytes). The sum stays in `r10`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 84       | `dec r11d`                            | It subtracts 1 from `r11d` (4 bytes). Writing to `r11d` sets the upper half of `r11` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 85       | `jnz .main_Thing`                     | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Thing`. If no, it simply goes on with the next line. |
| 86       | `lea rcx, [Form_Start]`               | It works out the address of `Form_Start` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 87       | `mov edx, ebx`                        | It copies the number in `ebx` into `edx`. `ebx` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 88       | `call printf`                         | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 89       | `xor ebx, ebx`                        | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 90       | `xor r12d, r12d`                      | It compares `r12d` with itself, bit by bit. Equal bits give 0, so `r12d` becomes 0. This is the short way to write 0 into a register. Writing to `r12d` sets the upper half of `r12` to 0. ZF becomes 1. |
| 91       | `mov r10, [Line_List+List.items]`     | It goes to the memory at the address of `Line_List` plus the distance of the field `List.items`, reads 8 bytes and copies them into `r10`. The memory keeps its number. The old number in `r10` is gone. No flag changes. |
| 92       | `mov r11d, [Line_List+List.count]`    | It goes to the memory at the address of `Line_List` plus the distance of the field `List.count`, reads 4 bytes and copies them into `r11d`. The memory keeps its number. The old number in `r11d` is gone. Writing to `r11d` sets the upper half of `r11` to 0. No flag changes. |
| 93       | `.main_Line:`                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Line`. |
| 94       | `mov eax, [r10+Line.action]`          | It goes to the memory at the address in `r10` plus the distance of the field `Line.action`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 95       | `cmp eax, 11`                         | It compares the number in `eax` (4 bytes) with the number 11. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 96       | `jne .main_Look`                      | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Look`. If no, it simply goes on with the next line. |
| 97       | `inc ebx`                             | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 98       | `.main_Look:`                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Look`. |
| 99       | `lea r8, [Known]`                     | It works out the address of `Known` and puts this address into `r8`. It only calculates: it does not read the memory. No flag changes. |
| 100      | `lea r9, [Known_End]`                 | It works out the address of `Known_End` and puts this address into `r9`. It only calculates: it does not read the memory. No flag changes. |
| 101      | `.main_Compare:`                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Compare`. |
| 102      | `cmp [r8], eax`                       | It compares the number in memory at the address in `r8` (4 bytes) with the number in `eax`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 103      | `je .main_Next`                       | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 104      | `add r8, 4`                           | It adds the number 4 to `r8` (8 bytes). The sum stays in `r8`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 105      | `cmp r8, r9`                          | It compares the number in `r8` (8 bytes) with the number in `r9`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 106      | `jb .main_Compare`                    | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Compare`. If no, it simply goes on with the next line. |
| 107      | `inc r12d`                            | It adds 1 to `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 108      | `.main_Next:`                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 109      | `add r10, Line_size`                  | It adds the number `Line_size` (the bytes of one whole `Line`) to `r10` (8 bytes). The sum stays in `r10`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 110      | `dec r11d`                            | It subtracts 1 from `r11d` (4 bytes). Writing to `r11d` sets the upper half of `r11` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 111      | `jnz .main_Line`                      | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Line`. If no, it simply goes on with the next line. |
| 112      | `lea rcx, [Form_Exit]`                | It works out the address of `Form_Exit` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 113      | `mov edx, ebx`                        | It copies the number in `ebx` into `edx`. `ebx` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 114      | `call printf`                         | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 115      | `lea rcx, [Form_Strange]`             | It works out the address of `Form_Strange` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 116      | `mov edx, r12d`                       | It copies the number in `r12d` into `edx`. `r12d` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 117      | `call printf`                         | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 118      | `jmp .main_Pop_Registers`             | It jumps to `.main_Pop_Registers`, always, without a question. The program goes on there. No flag changes. |
| 119      | `.main_Fault:`                        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Fault`. |
| 120      | `lea rcx, [Form_Fault]`               | It works out the address of `Form_Fault` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 121      | `call printf`                         | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 122      | `.main_Pop_Registers:`                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 123      | `xor eax, eax`                        | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 124      | `add rsp, 40`                         | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 125      | `pop r12`                             | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 126      | `pop rbx`                             | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 127      | `ret`                                 | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `check` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK104
PS> ..\engine\build.ps1 check
Built: check.exe
PS> gdb -q .\check.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff680931450 in main ()
(gdb) x/i $rip
=> 0x7ff680931450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 104 check
```

#### Step 1 of 492, line 61: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff680931450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff680cc35d0     140696699549136        r8  0x7bfa00           8124928              * rip    0x7ff680931451     <main+1>
  rbx 0x7ff680cc3490     140696699548816        r9  0x7b9e88           8101512                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x34f781381c9b     58237629504667         cs     0x33               51
  rdx 0x7b8d30           8097072                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff680a48140
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff680cc3490` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff680931450` and is now `0x7ff680931451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `90 34 cc 80 f6 7f 00 00`. As a number that is `0x7ff680cc3490`.

#### Step 2 of 492, line 62: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff680931451 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff680cc35d0     140696699549136        r8  0x7bfa00           8124928              * rip    0x7ff680931453     <main+3>
  rbx 0x7ff680cc3490     140696699548816        r9  0x7b9e88           8101512                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x34f781381c9b     58237629504667         cs     0x33               51
  rdx 0x7b8d30           8097072                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff680cc3490
0x5ffe88:    0x00007ff6809310c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff680a48140    0x00000000005ffedc
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff680931451` and is now `0x7ff680931453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 492, line 63: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff680931453 <main+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff680cc35d0     140696699549136        r8  0x7bfa00           8124928              * rip    0x7ff680931457     <main+7>
  rbx 0x7ff680cc3490     140696699548816        r9  0x7b9e88           8101512                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x34f781381c9b     58237629504667         cs     0x33               51
  rdx 0x7b8d30           8097072                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `rsp` held 6291064 (in hex `0x5ffe78`). The processor calculates 6291064 − 40 = 6291024 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe50`. `rip` was `0x7ff680931453` and is now `0x7ff680931457`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 492, line 64: `lea r12, [File_Map]`

*expect our own map*

```text
(gdb) x/i $rip
=> 0x7ff680931457 <main+7>:    lea    r12,[rip+0x119ba2]        # 0x7ff680a4b000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff680cc35d0     140696699549136        r8  0x7bfa00           8124928              * rip    0x7ff68093145e     <main+14>
  rbx 0x7ff680cc3490     140696699548816        r9  0x7b9e88           8101512                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x34f781381c9b     58237629504667         cs     0x33               51
  rdx 0x7b8d30           8097072                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff680a4b000` goes into `r12`. This is the address of `File_Map`.
- **Registers:**  `r12` was `0x1` and is now `0x7ff680a4b000`. `rip` was `0x7ff680931457` and is now `0x7ff68093145e`. The instruction is 7 bytes long (`4c 8d 25 a2 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 492, line 65: `cmp ecx, 2`

*was a file named?*

```text
(gdb) x/i $rip
=> 0x7ff68093145e <main+14>:    cmp    ecx,0x2
(gdb) stepi
(gdb) info registers
  rax 0x7ff680cc35d0     140696699549136        r8  0x7bfa00           8124928              * rip    0x7ff680931461     <main+17>
  rbx 0x7ff680cc3490     140696699548816        r9  0x7b9e88           8101512              * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x1                1                      r10 0x34f781381c9b     58237629504667         cs     0x33               51
  rdx 0x7b8d30           8097072                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `cmp` compares `ecx`, which holds `1`, with the number `2`. Secretly it subtracts: 1 − 2 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff68093145e` and is now `0x7ff680931461`. The instruction is 3 bytes long (`83 f9 02`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 492, line 66: `jb .main_Open`

*branch if not*

```text
(gdb) x/i $rip
=> 0x7ff680931461 <main+17>:    jb     0x7ff680931467 <main.main_Open>
(gdb) stepi
(gdb) info registers
  rax 0x7ff680cc35d0     140696699549136        r8  0x7bfa00           8124928              * rip    0x7ff680931467     <main.main_Open>
  rbx 0x7ff680cc3490     140696699548816        r9  0x7b9e88           8101512                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x1                1                      r10 0x34f781381c9b     58237629504667         cs     0x33               51
  rdx 0x7b8d30           8097072                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Open`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff680931461` and is now `0x7ff680931467`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 492, line 69: `mov rcx, r12`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff680931467 <main.main_Open>:    mov    rcx,r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff680cc35d0     140696699549136        r8  0x7bfa00           8124928              * rip    0x7ff68093146a     <main.main_Open+3>
  rbx 0x7ff680cc3490     140696699548816        r9  0x7b9e88           8101512                eflags 0x297              [ CF PF AF SF IF ]
* rcx 0x7ff680a4b000     140696696958976        r10 0x34f781381c9b     58237629504667         cs     0x33               51
  rdx 0x7b8d30           8097072                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It copies 8 bytes from `r12` into `rcx`. The number is `0x7ff680a4b000`. Before, `rcx` held `1`. That old number is gone now. `r12` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff680a4b000`. `rip` was `0x7ff680931467` and is now `0x7ff68093146a`. The instruction is 3 bytes long (`4c 89 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 492, line 70: `call Add_Wad`

*load it*

```text
(gdb) x/i $rip
=> 0x7ff68093146a <main.main_Open+3>:    call   0x7ff680934a8c <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68093146f     <main.main_Open+8>
  rbx 0x7ff680cc3490     140696699548816      * r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x7c6c80           8154240              * r10 0x5000000000000000 5764607523034234880    cs     0x33               51
* rdx 0x10000            65536                * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff680cc35d0` and is now `0x1`. `rcx` was `0x7ff680a4b000` and is now `0x7c6c80`. `rdx` was `0x7b8d30` and is now `0x10000`. `r8` was `0x7bfa00` and is now `0x7ffffffffffffffc`. `r9` was `0x7b9e88` and is now `0x0`. `r10` was `0x34f781381c9b` and is now `0x5000000000000000`. `r11` was `0x5ffe88` and is now `0x0`. `rip` was `0x7ff68093146a` and is now `0x7ff68093146f`. The instruction is 5 bytes long (`e8 1d 36 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 492, line 71: `lea rcx, [Name_Of_Map]`

*load the name of the map*

```text
(gdb) x/i $rip
=> 0x7ff68093146f <main.main_Open+8>:    lea    rcx,[rip+0x119ba1]        # 0x7ff680a4b017 <Name_Of_Map>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff680931476     <main.main_Open+15>
  rbx 0x7ff680cc3490     140696699548816        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff680a4b017     140696696958999        r10 0x5000000000000000 5764607523034234880    cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff680a4b017` goes into `rcx`. This is the address of `Name_Of_Map`.
- **Registers:**  `rcx` was `0x7c6c80` and is now `0x7ff680a4b017`. `rip` was `0x7ff68093146f` and is now `0x7ff680931476`. The instruction is 7 bytes long (`48 8d 0d a1 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 492, line 72: `call Load_Map`

*load all lists*

```text
(gdb) x/i $rip
=> 0x7ff680931476 <main.main_Open+15>:    call   0x7ff680932fab <Load_Map>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68093147b     <main.main_Open+20>
  rbx 0x7ff680cc3490     140696699548816      * r9  0x7b0070           8061040              * eflags 0x202              [ IF ]
* rcx 0x7c5e56           8150614              * r10 0x1                1                      cs     0x33               51
* rdx 0x7bc104           8110340              * r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It calls a function that we did not write: `Load_Map`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff680a4b017` and is now `0x7c5e56`. `rdx` was `0x10000` and is now `0x7bc104`. `r9` was `0x0` and is now `0x7b0070`. `r10` was `0x5000000000000000` and is now `0x1`. `r11` was `0x0` and is now `0x1`. `rip` was `0x7ff680931476` and is now `0x7ff68093147b`. The instruction is 5 bytes long (`e8 30 1b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 492, line 73: `test eax, eax`

*did it work?*

```text
(gdb) x/i $rip
=> 0x7ff68093147b <main.main_Open+20>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68093147d     <main.main_Open+22>
  rbx 0x7ff680cc3490     140696699548816        r9  0x7b0070           8061040                eflags 0x202              [ IF ]
  rcx 0x7c5e56           8150614                r10 0x1                1                      cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff68093147b` and is now `0x7ff68093147d`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 492, line 74: `jz .main_Fault`

*branch if not*

```text
(gdb) x/i $rip
=> 0x7ff68093147d <main.main_Open+22>:    je     0x7ff68093151c <main.main_Fault>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff680931483     <main.main_Open+28>
  rbx 0x7ff680cc3490     140696699548816        r9  0x7b0070           8061040                eflags 0x202              [ IF ]
  rcx 0x7c5e56           8150614                r10 0x1                1                      cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff68093147d` and is now `0x7ff680931483`. The instruction is 6 bytes long (`0f 84 99 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 492, line 75: `xor ebx, ebx`

*no start so far*

```text
(gdb) x/i $rip
=> 0x7ff680931483 <main.main_Open+28>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff680931485     <main.main_Open+30>
* rbx 0x0                0                      r9  0x7b0070           8061040              * eflags 0x246              [ PF ZF IF ]
  rcx 0x7c5e56           8150614                r10 0x1                1                      cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held `0x80cc3490`.
- **Registers:**  `rbx` was `0x7ff680cc3490` and is now `0x0`. `rip` was `0x7ff680931483` and is now `0x7ff680931485`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 492, line 76: `mov r10, [Place_List+List.items]`

*begin with the first thing*

```text
(gdb) x/i $rip
=> 0x7ff680931485 <main.main_Open+30>:    mov    r10,QWORD PTR [rip+0x11cf14]        # 0x7ff680a4e3a0 <Place_List+16>
(gdb) x/8xb 0x7ff680a4e3a0
0x7ff680a4e3a0 <Place_List+16>:    0x50    0xc0    0x7b    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68093148c     <main.main_Open+37>
  rbx 0x0                0                      r9  0x7b0070           8061040                eflags 0x246              [ PF ZF IF ]
  rcx 0x7c5e56           8150614              * r10 0x7bc050           8110160                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
(gdb) x/8xb 0x7ff680a4e3a0
0x7ff680a4e3a0 <Place_List+16>:    0x50    0xc0    0x7b    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff680a4e3a0`. It copies 8 bytes from the memory at `[Place_List+List.items]` into `r10`. The number is 8110160 (in hex `0x7bc050`). Before, `r10` held `1`. That old number is gone now. The memory at `[Place_List+List.items]` still holds its number, because `mov` only copies.
- **Registers:**  `r10` was `0x1` and is now `0x7bc050`. `rip` was `0x7ff680931485` and is now `0x7ff68093148c`. The instruction is 7 bytes long (`4c 8b 15 14 cf 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff680a4e3a0`: `50 c0 7b 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 8110160 (in hex `0x7bc050`).

#### Step 15 of 492, line 77: `mov r11d, [Place_List+List.count]`

*load the number of things*

```text
(gdb) x/i $rip
=> 0x7ff68093148c <main.main_Open+37>:    mov    r11d,DWORD PTR [rip+0x11cf15]        # 0x7ff680a4e3a8 <Place_List+24>
(gdb) x/4xb 0x7ff680a4e3a8
0x7ff680a4e3a8 <Place_List+24>:    0x0a    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff680931493     <main.main_Thing>
  rbx 0x0                0                      r9  0x7b0070           8061040                eflags 0x246              [ PF ZF IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc050           8110160                cs     0x33               51
  rdx 0x7bc104           8110340              * r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
(gdb) x/4xb 0x7ff680a4e3a8
0x7ff680a4e3a8 <Place_List+24>:    0x0a    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff680a4e3a8`. It copies 4 bytes from the memory at `[Place_List+List.count]` into `r11d`. The number is 10 (in hex `0xa`). Before, `r11d` held `1`. That old number is gone now. The memory at `[Place_List+List.count]` still holds its number, because `mov` only copies. `r11d` is the lower half of `r11`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r11` was `0x1` and is now `0xa`. `rip` was `0x7ff68093148c` and is now `0x7ff680931493`. The instruction is 7 bytes long (`44 8b 1d 15 cf 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff680a4e3a8`: `0a 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 10 (in hex `0xa`).

#### Step 16 of 492, line 79: `cmp dword [r10+Place.type], 1`

*is it the start of the player?*

```text
(gdb) x/i $rip
=> 0x7ff680931493 <main.main_Thing>:    cmp    DWORD PTR [r10+0xc],0x1
(gdb) x/4xb 0x7bc05c
0x7bc05c:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff680931498     <main.main_Thing+5>
  rbx 0x0                0                      r9  0x7b0070           8061040                eflags 0x246              [ PF ZF IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc050           8110160                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
(gdb) x/4xb 0x7bc05c
0x7bc05c:    0x01    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds 8110160 (in hex `0x7bc050`). It calculates `r10+0xc` and gets `0x7bc05c`. `cmp` compares the memory at `[r10+Place.type]`, which holds `1`, with the number `1`. Secretly it subtracts: 1 − 1 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff680931493` and is now `0x7ff680931498`. The instruction is 5 bytes long (`41 83 7a 0c 01`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7bc05c`: `01 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 17 of 492, line 80: `sete al`

*1 if it is*

```text
(gdb) x/i $rip
=> 0x7ff680931498 <main.main_Thing+5>:    sete   al
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68093149b     <main.main_Thing+8>
  rbx 0x0                0                      r9  0x7b0070           8061040                eflags 0x246              [ PF ZF IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc050           8110160                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is yes, so `al` becomes 1.
- **Registers:**  `rip` was `0x7ff680931498` and is now `0x7ff68093149b`. The instruction is 3 bytes long (`0f 94 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 492, line 81: `movzx eax, al`

*make it 32 bits wide*

```text
(gdb) x/i $rip
=> 0x7ff68093149b <main.main_Thing+8>:    movzx  eax,al
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68093149e     <main.main_Thing+11>
  rbx 0x0                0                      r9  0x7b0070           8061040                eflags 0x246              [ PF ZF IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc050           8110160                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It takes the small number `1` from `al` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rip` was `0x7ff68093149b` and is now `0x7ff68093149e`. The instruction is 3 bytes long (`0f b6 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 492, line 82: `add ebx, eax`

*count it*

```text
(gdb) x/i $rip
=> 0x7ff68093149e <main.main_Thing+11>:    add    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314a0     <main.main_Thing+13>
* rbx 0x1                1                      r9  0x7b0070           8061040              * eflags 0x202              [ IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc050           8110160                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `ebx` held `0`. `eax` holds `1`. The processor calculates 0 + 1 = 1 and puts the result into `ebx`.
- **Registers:**  `rbx` was `0x0` and is now `0x1`. `rip` was `0x7ff68093149e` and is now `0x7ff6809314a0`. The instruction is 2 bytes long (`01 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 492, line 83: `add r10, Place_size`

*go to the next thing*

```text
(gdb) x/i $rip
=> 0x7ff6809314a0 <main.main_Thing+13>:    add    r10,0x14
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314a4     <main.main_Thing+17>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x202              [ IF ]
  rcx 0x7c5e56           8150614              * r10 0x7bc064           8110180                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `r10` held 8110160 (in hex `0x7bc050`). The processor calculates 8110160 + 20 = 8110180 and puts the result into `r10`.
- **Registers:**  `r10` was `0x7bc050` and is now `0x7bc064`. `rip` was `0x7ff6809314a0` and is now `0x7ff6809314a4`. The instruction is 4 bytes long (`49 83 c2 14`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 492, line 84: `dec r11d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff6809314a4 <main.main_Thing+17>:    dec    r11d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314a7     <main.main_Thing+20>
  rbx 0x1                1                      r9  0x7b0070           8061040              * eflags 0x206              [ PF IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc064           8110180                cs     0x33               51
  rdx 0x7bc104           8110340              * r11 0x9                9                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `r11d` held 10 (in hex `0xa`). `dec` subtracts 1, and now it holds `9`.
- **Registers:**  `r11` was `0xa` and is now `0x9`. `rip` was `0x7ff6809314a4` and is now `0x7ff6809314a7`. The instruction is 3 bytes long (`41 ff cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 492, line 85: `jnz .main_Thing`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6809314a7 <main.main_Thing+20>:    jne    0x7ff680931493 <main.main_Thing>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff680931493     <main.main_Thing>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x206              [ PF IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc064           8110180                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x9                9                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Thing`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6809314a7` and is now `0x7ff680931493`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 492, line 79: `cmp dword [r10+Place.type], 1`

*is it the start of the player?*

```text
(gdb) x/i $rip
=> 0x7ff680931493 <main.main_Thing>:    cmp    DWORD PTR [r10+0xc],0x1
(gdb) x/4xb 0x7bc070
0x7bc070:    0xd1    0x07    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff680931498     <main.main_Thing+5>
  rbx 0x1                1                      r9  0x7b0070           8061040              * eflags 0x202              [ IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc064           8110180                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x9                9                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
(gdb) x/4xb 0x7bc070
0x7bc070:    0xd1    0x07    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds 8110180 (in hex `0x7bc064`). It calculates `r10+0xc` and gets `0x7bc070`. `cmp` compares the memory at `[r10+Place.type]`, which holds 2001 (in hex `0x7d1`), with the number `1`. Secretly it subtracts: 2001 − 1 = 2000. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff680931493` and is now `0x7ff680931498`. The instruction is 5 bytes long (`41 83 7a 0c 01`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7bc070`: `d1 07 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 2001 (in hex `0x7d1`).

#### Step 24 of 492, line 80: `sete al`

*1 if it is*

```text
(gdb) x/i $rip
=> 0x7ff680931498 <main.main_Thing+5>:    sete   al
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68093149b     <main.main_Thing+8>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x202              [ IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc064           8110180                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x9                9                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is no, so `al` becomes 0.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff680931498` and is now `0x7ff68093149b`. The instruction is 3 bytes long (`0f 94 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 492, line 81: `movzx eax, al`

*make it 32 bits wide*

```text
(gdb) x/i $rip
=> 0x7ff68093149b <main.main_Thing+8>:    movzx  eax,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68093149e     <main.main_Thing+11>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x202              [ IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc064           8110180                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x9                9                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It takes the small number `0` from `al` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rip` was `0x7ff68093149b` and is now `0x7ff68093149e`. The instruction is 3 bytes long (`0f b6 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 492, line 82: `add ebx, eax`

*count it*

```text
(gdb) x/i $rip
=> 0x7ff68093149e <main.main_Thing+11>:    add    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314a0     <main.main_Thing+13>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x202              [ IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc064           8110180                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x9                9                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `ebx` held `1`. `eax` holds `0`. The processor calculates 1 + 0 = 1 and puts the result into `ebx`.
- **Registers:**  `rip` was `0x7ff68093149e` and is now `0x7ff6809314a0`. The instruction is 2 bytes long (`01 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 492, line 83: `add r10, Place_size`

*go to the next thing*

```text
(gdb) x/i $rip
=> 0x7ff6809314a0 <main.main_Thing+13>:    add    r10,0x14
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314a4     <main.main_Thing+17>
  rbx 0x1                1                      r9  0x7b0070           8061040              * eflags 0x206              [ PF IF ]
  rcx 0x7c5e56           8150614              * r10 0x7bc078           8110200                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x9                9                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `r10` held 8110180 (in hex `0x7bc064`). The processor calculates 8110180 + 20 = 8110200 and puts the result into `r10`.
- **Registers:**  `r10` was `0x7bc064` and is now `0x7bc078`. `rip` was `0x7ff6809314a0` and is now `0x7ff6809314a4`. The instruction is 4 bytes long (`49 83 c2 14`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 492, line 84: `dec r11d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff6809314a4 <main.main_Thing+17>:    dec    r11d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314a7     <main.main_Thing+20>
  rbx 0x1                1                      r9  0x7b0070           8061040              * eflags 0x202              [ IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc078           8110200                cs     0x33               51
  rdx 0x7bc104           8110340              * r11 0x8                8                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `r11d` held `9`. `dec` subtracts 1, and now it holds `8`.
- **Registers:**  `r11` was `0x9` and is now `0x8`. `rip` was `0x7ff6809314a4` and is now `0x7ff6809314a7`. The instruction is 3 bytes long (`41 ff cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 492, line 85: `jnz .main_Thing`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6809314a7 <main.main_Thing+20>:    jne    0x7ff680931493 <main.main_Thing>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff680931493     <main.main_Thing>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x202              [ IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc078           8110200                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x8                8                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Thing`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6809314a7` and is now `0x7ff680931493`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 492, line 79: `cmp dword [r10+Place.type], 1`

*is it the start of the player?*

```text
(gdb) x/i $rip
=> 0x7ff680931493 <main.main_Thing>:    cmp    DWORD PTR [r10+0xc],0x1
(gdb) x/4xb 0x7bc084
0x7bc084:    0xd8    0x07    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff680931498     <main.main_Thing+5>
  rbx 0x1                1                      r9  0x7b0070           8061040              * eflags 0x206              [ PF IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc078           8110200                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x8                8                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
(gdb) x/4xb 0x7bc084
0x7bc084:    0xd8    0x07    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds 8110200 (in hex `0x7bc078`). It calculates `r10+0xc` and gets `0x7bc084`. `cmp` compares the memory at `[r10+Place.type]`, which holds 2008 (in hex `0x7d8`), with the number `1`. Secretly it subtracts: 2008 − 1 = 2007. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff680931493` and is now `0x7ff680931498`. The instruction is 5 bytes long (`41 83 7a 0c 01`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7bc084`: `d8 07 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 2008 (in hex `0x7d8`).

#### Step 31 of 492, line 80: `sete al`

*1 if it is*

```text
(gdb) x/i $rip
=> 0x7ff680931498 <main.main_Thing+5>:    sete   al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68093149b     <main.main_Thing+8>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x206              [ PF IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc078           8110200                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x8                8                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is no, so `al` becomes 0.
- **Registers:**  `rip` was `0x7ff680931498` and is now `0x7ff68093149b`. The instruction is 3 bytes long (`0f 94 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 492, line 81: `movzx eax, al`

*make it 32 bits wide*

```text
(gdb) x/i $rip
=> 0x7ff68093149b <main.main_Thing+8>:    movzx  eax,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68093149e     <main.main_Thing+11>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x206              [ PF IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc078           8110200                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x8                8                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It takes the small number `0` from `al` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rip` was `0x7ff68093149b` and is now `0x7ff68093149e`. The instruction is 3 bytes long (`0f b6 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 492, line 82: `add ebx, eax`

*count it*

```text
(gdb) x/i $rip
=> 0x7ff68093149e <main.main_Thing+11>:    add    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314a0     <main.main_Thing+13>
  rbx 0x1                1                      r9  0x7b0070           8061040              * eflags 0x202              [ IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc078           8110200                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x8                8                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `ebx` held `1`. `eax` holds `0`. The processor calculates 1 + 0 = 1 and puts the result into `ebx`.
- **Registers:**  `rip` was `0x7ff68093149e` and is now `0x7ff6809314a0`. The instruction is 2 bytes long (`01 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 492, line 83: `add r10, Place_size`

*go to the next thing*

```text
(gdb) x/i $rip
=> 0x7ff6809314a0 <main.main_Thing+13>:    add    r10,0x14
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314a4     <main.main_Thing+17>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x202              [ IF ]
  rcx 0x7c5e56           8150614              * r10 0x7bc08c           8110220                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x8                8                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `r10` held 8110200 (in hex `0x7bc078`). The processor calculates 8110200 + 20 = 8110220 and puts the result into `r10`.
- **Registers:**  `r10` was `0x7bc078` and is now `0x7bc08c`. `rip` was `0x7ff6809314a0` and is now `0x7ff6809314a4`. The instruction is 4 bytes long (`49 83 c2 14`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 492, line 84: `dec r11d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff6809314a4 <main.main_Thing+17>:    dec    r11d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314a7     <main.main_Thing+20>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x202              [ IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc08c           8110220                cs     0x33               51
  rdx 0x7bc104           8110340              * r11 0x7                7                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `r11d` held `8`. `dec` subtracts 1, and now it holds `7`.
- **Registers:**  `r11` was `0x8` and is now `0x7`. `rip` was `0x7ff6809314a4` and is now `0x7ff6809314a7`. The instruction is 3 bytes long (`41 ff cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 492, line 85: `jnz .main_Thing`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6809314a7 <main.main_Thing+20>:    jne    0x7ff680931493 <main.main_Thing>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff680931493     <main.main_Thing>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x202              [ IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc08c           8110220                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x7                7                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Thing`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6809314a7` and is now `0x7ff680931493`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 492, line 79: `cmp dword [r10+Place.type], 1`

*is it the start of the player?*

```text
(gdb) x/i $rip
=> 0x7ff680931493 <main.main_Thing>:    cmp    DWORD PTR [r10+0xc],0x1
(gdb) x/4xb 0x7bc098
0x7bc098:    0xbc    0x0b    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff680931498     <main.main_Thing+5>
  rbx 0x1                1                      r9  0x7b0070           8061040              * eflags 0x206              [ PF IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc08c           8110220                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x7                7                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
(gdb) x/4xb 0x7bc098
0x7bc098:    0xbc    0x0b    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds 8110220 (in hex `0x7bc08c`). It calculates `r10+0xc` and gets `0x7bc098`. `cmp` compares the memory at `[r10+Place.type]`, which holds 3004 (in hex `0xbbc`), with the number `1`. Secretly it subtracts: 3004 − 1 = 3003. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff680931493` and is now `0x7ff680931498`. The instruction is 5 bytes long (`41 83 7a 0c 01`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7bc098`: `bc 0b 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 3004 (in hex `0xbbc`).

#### Step 38 of 492, line 80: `sete al`

*1 if it is*

```text
(gdb) x/i $rip
=> 0x7ff680931498 <main.main_Thing+5>:    sete   al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68093149b     <main.main_Thing+8>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x206              [ PF IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc08c           8110220                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x7                7                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is no, so `al` becomes 0.
- **Registers:**  `rip` was `0x7ff680931498` and is now `0x7ff68093149b`. The instruction is 3 bytes long (`0f 94 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 492, line 81: `movzx eax, al`

*make it 32 bits wide*

```text
(gdb) x/i $rip
=> 0x7ff68093149b <main.main_Thing+8>:    movzx  eax,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68093149e     <main.main_Thing+11>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x206              [ PF IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc08c           8110220                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x7                7                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It takes the small number `0` from `al` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rip` was `0x7ff68093149b` and is now `0x7ff68093149e`. The instruction is 3 bytes long (`0f b6 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 492, line 82: `add ebx, eax`

*count it*

```text
(gdb) x/i $rip
=> 0x7ff68093149e <main.main_Thing+11>:    add    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314a0     <main.main_Thing+13>
  rbx 0x1                1                      r9  0x7b0070           8061040              * eflags 0x202              [ IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc08c           8110220                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x7                7                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `ebx` held `1`. `eax` holds `0`. The processor calculates 1 + 0 = 1 and puts the result into `ebx`.
- **Registers:**  `rip` was `0x7ff68093149e` and is now `0x7ff6809314a0`. The instruction is 2 bytes long (`01 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 492, line 83: `add r10, Place_size`

*go to the next thing*

```text
(gdb) x/i $rip
=> 0x7ff6809314a0 <main.main_Thing+13>:    add    r10,0x14
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314a4     <main.main_Thing+17>
  rbx 0x1                1                      r9  0x7b0070           8061040              * eflags 0x216              [ PF AF IF ]
  rcx 0x7c5e56           8150614              * r10 0x7bc0a0           8110240                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x7                7                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `r10` held 8110220 (in hex `0x7bc08c`). The processor calculates 8110220 + 20 = 8110240 and puts the result into `r10`.
- **Registers:**  `r10` was `0x7bc08c` and is now `0x7bc0a0`. `rip` was `0x7ff6809314a0` and is now `0x7ff6809314a4`. The instruction is 4 bytes long (`49 83 c2 14`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 492, line 84: `dec r11d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff6809314a4 <main.main_Thing+17>:    dec    r11d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314a7     <main.main_Thing+20>
  rbx 0x1                1                      r9  0x7b0070           8061040              * eflags 0x206              [ PF IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc0a0           8110240                cs     0x33               51
  rdx 0x7bc104           8110340              * r11 0x6                6                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `r11d` held `7`. `dec` subtracts 1, and now it holds `6`.
- **Registers:**  `r11` was `0x7` and is now `0x6`. `rip` was `0x7ff6809314a4` and is now `0x7ff6809314a7`. The instruction is 3 bytes long (`41 ff cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 492, line 85: `jnz .main_Thing`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6809314a7 <main.main_Thing+20>:    jne    0x7ff680931493 <main.main_Thing>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff680931493     <main.main_Thing>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x206              [ PF IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc0a0           8110240                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x6                6                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Thing`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6809314a7` and is now `0x7ff680931493`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 492, line 79: `cmp dword [r10+Place.type], 1`

*is it the start of the player?*

```text
(gdb) x/i $rip
=> 0x7ff680931493 <main.main_Thing>:    cmp    DWORD PTR [r10+0xc],0x1
(gdb) x/4xb 0x7bc0ac
0x7bc0ac:    0xb9    0x0b    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff680931498     <main.main_Thing+5>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x206              [ PF IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc0a0           8110240                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x6                6                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
(gdb) x/4xb 0x7bc0ac
0x7bc0ac:    0xb9    0x0b    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds 8110240 (in hex `0x7bc0a0`). It calculates `r10+0xc` and gets `0x7bc0ac`. `cmp` compares the memory at `[r10+Place.type]`, which holds 3001 (in hex `0xbb9`), with the number `1`. Secretly it subtracts: 3001 − 1 = 3000. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff680931493` and is now `0x7ff680931498`. The instruction is 5 bytes long (`41 83 7a 0c 01`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7bc0ac`: `b9 0b 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 3001 (in hex `0xbb9`).

#### Step 45 of 492, line 80: `sete al`

*1 if it is*

```text
(gdb) x/i $rip
=> 0x7ff680931498 <main.main_Thing+5>:    sete   al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68093149b     <main.main_Thing+8>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x206              [ PF IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc0a0           8110240                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x6                6                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is no, so `al` becomes 0.
- **Registers:**  `rip` was `0x7ff680931498` and is now `0x7ff68093149b`. The instruction is 3 bytes long (`0f 94 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 492, line 81: `movzx eax, al`

*make it 32 bits wide*

```text
(gdb) x/i $rip
=> 0x7ff68093149b <main.main_Thing+8>:    movzx  eax,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68093149e     <main.main_Thing+11>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x206              [ PF IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc0a0           8110240                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x6                6                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It takes the small number `0` from `al` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rip` was `0x7ff68093149b` and is now `0x7ff68093149e`. The instruction is 3 bytes long (`0f b6 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 492, line 82: `add ebx, eax`

*count it*

```text
(gdb) x/i $rip
=> 0x7ff68093149e <main.main_Thing+11>:    add    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314a0     <main.main_Thing+13>
  rbx 0x1                1                      r9  0x7b0070           8061040              * eflags 0x202              [ IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc0a0           8110240                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x6                6                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `ebx` held `1`. `eax` holds `0`. The processor calculates 1 + 0 = 1 and puts the result into `ebx`.
- **Registers:**  `rip` was `0x7ff68093149e` and is now `0x7ff6809314a0`. The instruction is 2 bytes long (`01 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 492, line 83: `add r10, Place_size`

*go to the next thing*

```text
(gdb) x/i $rip
=> 0x7ff6809314a0 <main.main_Thing+13>:    add    r10,0x14
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314a4     <main.main_Thing+17>
  rbx 0x1                1                      r9  0x7b0070           8061040              * eflags 0x206              [ PF IF ]
  rcx 0x7c5e56           8150614              * r10 0x7bc0b4           8110260                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x6                6                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `r10` held 8110240 (in hex `0x7bc0a0`). The processor calculates 8110240 + 20 = 8110260 and puts the result into `r10`.
- **Registers:**  `r10` was `0x7bc0a0` and is now `0x7bc0b4`. `rip` was `0x7ff6809314a0` and is now `0x7ff6809314a4`. The instruction is 4 bytes long (`49 83 c2 14`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 492, line 84: `dec r11d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff6809314a4 <main.main_Thing+17>:    dec    r11d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314a7     <main.main_Thing+20>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x206              [ PF IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc0b4           8110260                cs     0x33               51
  rdx 0x7bc104           8110340              * r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `r11d` held `6`. `dec` subtracts 1, and now it holds `5`.
- **Registers:**  `r11` was `0x6` and is now `0x5`. `rip` was `0x7ff6809314a4` and is now `0x7ff6809314a7`. The instruction is 3 bytes long (`41 ff cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 492, line 85: `jnz .main_Thing`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6809314a7 <main.main_Thing+20>:    jne    0x7ff680931493 <main.main_Thing>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff680931493     <main.main_Thing>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x206              [ PF IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc0b4           8110260                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Thing`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6809314a7` and is now `0x7ff680931493`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 492, line 79: `cmp dword [r10+Place.type], 1`

*is it the start of the player?*

```text
(gdb) x/i $rip
=> 0x7ff680931493 <main.main_Thing>:    cmp    DWORD PTR [r10+0xc],0x1
(gdb) x/4xb 0x7bc0c0
0x7bc0c0:    0xdc    0x07    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff680931498     <main.main_Thing+5>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x206              [ PF IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc0b4           8110260                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
(gdb) x/4xb 0x7bc0c0
0x7bc0c0:    0xdc    0x07    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds 8110260 (in hex `0x7bc0b4`). It calculates `r10+0xc` and gets `0x7bc0c0`. `cmp` compares the memory at `[r10+Place.type]`, which holds 2012 (in hex `0x7dc`), with the number `1`. Secretly it subtracts: 2012 − 1 = 2011. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff680931493` and is now `0x7ff680931498`. The instruction is 5 bytes long (`41 83 7a 0c 01`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7bc0c0`: `dc 07 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 2012 (in hex `0x7dc`).

#### Step 52 of 492, line 80: `sete al`

*1 if it is*

```text
(gdb) x/i $rip
=> 0x7ff680931498 <main.main_Thing+5>:    sete   al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68093149b     <main.main_Thing+8>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x206              [ PF IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc0b4           8110260                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is no, so `al` becomes 0.
- **Registers:**  `rip` was `0x7ff680931498` and is now `0x7ff68093149b`. The instruction is 3 bytes long (`0f 94 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 492, line 81: `movzx eax, al`

*make it 32 bits wide*

```text
(gdb) x/i $rip
=> 0x7ff68093149b <main.main_Thing+8>:    movzx  eax,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68093149e     <main.main_Thing+11>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x206              [ PF IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc0b4           8110260                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It takes the small number `0` from `al` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rip` was `0x7ff68093149b` and is now `0x7ff68093149e`. The instruction is 3 bytes long (`0f b6 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 492, line 82: `add ebx, eax`

*count it*

```text
(gdb) x/i $rip
=> 0x7ff68093149e <main.main_Thing+11>:    add    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314a0     <main.main_Thing+13>
  rbx 0x1                1                      r9  0x7b0070           8061040              * eflags 0x202              [ IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc0b4           8110260                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `ebx` held `1`. `eax` holds `0`. The processor calculates 1 + 0 = 1 and puts the result into `ebx`.
- **Registers:**  `rip` was `0x7ff68093149e` and is now `0x7ff6809314a0`. The instruction is 2 bytes long (`01 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 492, line 83: `add r10, Place_size`

*go to the next thing*

```text
(gdb) x/i $rip
=> 0x7ff6809314a0 <main.main_Thing+13>:    add    r10,0x14
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314a4     <main.main_Thing+17>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x202              [ IF ]
  rcx 0x7c5e56           8150614              * r10 0x7bc0c8           8110280                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `r10` held 8110260 (in hex `0x7bc0b4`). The processor calculates 8110260 + 20 = 8110280 and puts the result into `r10`.
- **Registers:**  `r10` was `0x7bc0b4` and is now `0x7bc0c8`. `rip` was `0x7ff6809314a0` and is now `0x7ff6809314a4`. The instruction is 4 bytes long (`49 83 c2 14`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 492, line 84: `dec r11d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff6809314a4 <main.main_Thing+17>:    dec    r11d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314a7     <main.main_Thing+20>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x202              [ IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc0c8           8110280                cs     0x33               51
  rdx 0x7bc104           8110340              * r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `r11d` held `5`. `dec` subtracts 1, and now it holds `4`.
- **Registers:**  `r11` was `0x5` and is now `0x4`. `rip` was `0x7ff6809314a4` and is now `0x7ff6809314a7`. The instruction is 3 bytes long (`41 ff cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 492, line 85: `jnz .main_Thing`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6809314a7 <main.main_Thing+20>:    jne    0x7ff680931493 <main.main_Thing>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff680931493     <main.main_Thing>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x202              [ IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc0c8           8110280                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Thing`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6809314a7` and is now `0x7ff680931493`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 492, line 79: `cmp dword [r10+Place.type], 1`

*is it the start of the player?*

```text
(gdb) x/i $rip
=> 0x7ff680931493 <main.main_Thing>:    cmp    DWORD PTR [r10+0xc],0x1
(gdb) x/4xb 0x7bc0d4
0x7bc0d4:    0xf3    0x07    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff680931498     <main.main_Thing+5>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x202              [ IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc0c8           8110280                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
(gdb) x/4xb 0x7bc0d4
0x7bc0d4:    0xf3    0x07    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds 8110280 (in hex `0x7bc0c8`). It calculates `r10+0xc` and gets `0x7bc0d4`. `cmp` compares the memory at `[r10+Place.type]`, which holds 2035 (in hex `0x7f3`), with the number `1`. Secretly it subtracts: 2035 − 1 = 2034. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff680931493` and is now `0x7ff680931498`. The instruction is 5 bytes long (`41 83 7a 0c 01`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7bc0d4`: `f3 07 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 2035 (in hex `0x7f3`).

#### Step 59 of 492, line 80: `sete al`

*1 if it is*

```text
(gdb) x/i $rip
=> 0x7ff680931498 <main.main_Thing+5>:    sete   al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68093149b     <main.main_Thing+8>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x202              [ IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc0c8           8110280                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is no, so `al` becomes 0.
- **Registers:**  `rip` was `0x7ff680931498` and is now `0x7ff68093149b`. The instruction is 3 bytes long (`0f 94 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 492, line 81: `movzx eax, al`

*make it 32 bits wide*

```text
(gdb) x/i $rip
=> 0x7ff68093149b <main.main_Thing+8>:    movzx  eax,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68093149e     <main.main_Thing+11>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x202              [ IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc0c8           8110280                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It takes the small number `0` from `al` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rip` was `0x7ff68093149b` and is now `0x7ff68093149e`. The instruction is 3 bytes long (`0f b6 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 492, line 82: `add ebx, eax`

*count it*

```text
(gdb) x/i $rip
=> 0x7ff68093149e <main.main_Thing+11>:    add    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314a0     <main.main_Thing+13>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x202              [ IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc0c8           8110280                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `ebx` held `1`. `eax` holds `0`. The processor calculates 1 + 0 = 1 and puts the result into `ebx`.
- **Registers:**  `rip` was `0x7ff68093149e` and is now `0x7ff6809314a0`. The instruction is 2 bytes long (`01 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 492, line 83: `add r10, Place_size`

*go to the next thing*

```text
(gdb) x/i $rip
=> 0x7ff6809314a0 <main.main_Thing+13>:    add    r10,0x14
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314a4     <main.main_Thing+17>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x202              [ IF ]
  rcx 0x7c5e56           8150614              * r10 0x7bc0dc           8110300                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `r10` held 8110280 (in hex `0x7bc0c8`). The processor calculates 8110280 + 20 = 8110300 and puts the result into `r10`.
- **Registers:**  `r10` was `0x7bc0c8` and is now `0x7bc0dc`. `rip` was `0x7ff6809314a0` and is now `0x7ff6809314a4`. The instruction is 4 bytes long (`49 83 c2 14`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 492, line 84: `dec r11d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff6809314a4 <main.main_Thing+17>:    dec    r11d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314a7     <main.main_Thing+20>
  rbx 0x1                1                      r9  0x7b0070           8061040              * eflags 0x206              [ PF IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc0dc           8110300                cs     0x33               51
  rdx 0x7bc104           8110340              * r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `r11d` held `4`. `dec` subtracts 1, and now it holds `3`.
- **Registers:**  `r11` was `0x4` and is now `0x3`. `rip` was `0x7ff6809314a4` and is now `0x7ff6809314a7`. The instruction is 3 bytes long (`41 ff cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 492, line 85: `jnz .main_Thing`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6809314a7 <main.main_Thing+20>:    jne    0x7ff680931493 <main.main_Thing>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff680931493     <main.main_Thing>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x206              [ PF IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc0dc           8110300                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Thing`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6809314a7` and is now `0x7ff680931493`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 492, line 79: `cmp dword [r10+Place.type], 1`

*is it the start of the player?*

```text
(gdb) x/i $rip
=> 0x7ff680931493 <main.main_Thing>:    cmp    DWORD PTR [r10+0xc],0x1
(gdb) x/4xb 0x7bc0e8
0x7bc0e8:    0xf3    0x07    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff680931498     <main.main_Thing+5>
  rbx 0x1                1                      r9  0x7b0070           8061040              * eflags 0x202              [ IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc0dc           8110300                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
(gdb) x/4xb 0x7bc0e8
0x7bc0e8:    0xf3    0x07    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds 8110300 (in hex `0x7bc0dc`). It calculates `r10+0xc` and gets `0x7bc0e8`. `cmp` compares the memory at `[r10+Place.type]`, which holds 2035 (in hex `0x7f3`), with the number `1`. Secretly it subtracts: 2035 − 1 = 2034. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff680931493` and is now `0x7ff680931498`. The instruction is 5 bytes long (`41 83 7a 0c 01`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7bc0e8`: `f3 07 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 2035 (in hex `0x7f3`).

#### Step 66 of 492, line 80: `sete al`

*1 if it is*

```text
(gdb) x/i $rip
=> 0x7ff680931498 <main.main_Thing+5>:    sete   al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68093149b     <main.main_Thing+8>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x202              [ IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc0dc           8110300                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is no, so `al` becomes 0.
- **Registers:**  `rip` was `0x7ff680931498` and is now `0x7ff68093149b`. The instruction is 3 bytes long (`0f 94 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 492, line 81: `movzx eax, al`

*make it 32 bits wide*

```text
(gdb) x/i $rip
=> 0x7ff68093149b <main.main_Thing+8>:    movzx  eax,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68093149e     <main.main_Thing+11>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x202              [ IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc0dc           8110300                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It takes the small number `0` from `al` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rip` was `0x7ff68093149b` and is now `0x7ff68093149e`. The instruction is 3 bytes long (`0f b6 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 492, line 82: `add ebx, eax`

*count it*

```text
(gdb) x/i $rip
=> 0x7ff68093149e <main.main_Thing+11>:    add    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314a0     <main.main_Thing+13>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x202              [ IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc0dc           8110300                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `ebx` held `1`. `eax` holds `0`. The processor calculates 1 + 0 = 1 and puts the result into `ebx`.
- **Registers:**  `rip` was `0x7ff68093149e` and is now `0x7ff6809314a0`. The instruction is 2 bytes long (`01 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 492, line 83: `add r10, Place_size`

*go to the next thing*

```text
(gdb) x/i $rip
=> 0x7ff6809314a0 <main.main_Thing+13>:    add    r10,0x14
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314a4     <main.main_Thing+17>
  rbx 0x1                1                      r9  0x7b0070           8061040              * eflags 0x216              [ PF AF IF ]
  rcx 0x7c5e56           8150614              * r10 0x7bc0f0           8110320                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `r10` held 8110300 (in hex `0x7bc0dc`). The processor calculates 8110300 + 20 = 8110320 and puts the result into `r10`.
- **Registers:**  `r10` was `0x7bc0dc` and is now `0x7bc0f0`. `rip` was `0x7ff6809314a0` and is now `0x7ff6809314a4`. The instruction is 4 bytes long (`49 83 c2 14`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 492, line 84: `dec r11d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff6809314a4 <main.main_Thing+17>:    dec    r11d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314a7     <main.main_Thing+20>
  rbx 0x1                1                      r9  0x7b0070           8061040              * eflags 0x202              [ IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc0f0           8110320                cs     0x33               51
  rdx 0x7bc104           8110340              * r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `r11d` held `3`. `dec` subtracts 1, and now it holds `2`.
- **Registers:**  `r11` was `0x3` and is now `0x2`. `rip` was `0x7ff6809314a4` and is now `0x7ff6809314a7`. The instruction is 3 bytes long (`41 ff cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 492, line 85: `jnz .main_Thing`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6809314a7 <main.main_Thing+20>:    jne    0x7ff680931493 <main.main_Thing>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff680931493     <main.main_Thing>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x202              [ IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc0f0           8110320                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Thing`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6809314a7` and is now `0x7ff680931493`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 492, line 79: `cmp dword [r10+Place.type], 1`

*is it the start of the player?*

```text
(gdb) x/i $rip
=> 0x7ff680931493 <main.main_Thing>:    cmp    DWORD PTR [r10+0xc],0x1
(gdb) x/4xb 0x7bc0fc
0x7bc0fc:    0xec    0x07    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff680931498     <main.main_Thing+5>
  rbx 0x1                1                      r9  0x7b0070           8061040              * eflags 0x206              [ PF IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc0f0           8110320                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
(gdb) x/4xb 0x7bc0fc
0x7bc0fc:    0xec    0x07    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds 8110320 (in hex `0x7bc0f0`). It calculates `r10+0xc` and gets `0x7bc0fc`. `cmp` compares the memory at `[r10+Place.type]`, which holds 2028 (in hex `0x7ec`), with the number `1`. Secretly it subtracts: 2028 − 1 = 2027. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff680931493` and is now `0x7ff680931498`. The instruction is 5 bytes long (`41 83 7a 0c 01`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7bc0fc`: `ec 07 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 2028 (in hex `0x7ec`).

#### Step 73 of 492, line 80: `sete al`

*1 if it is*

```text
(gdb) x/i $rip
=> 0x7ff680931498 <main.main_Thing+5>:    sete   al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68093149b     <main.main_Thing+8>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x206              [ PF IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc0f0           8110320                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is no, so `al` becomes 0.
- **Registers:**  `rip` was `0x7ff680931498` and is now `0x7ff68093149b`. The instruction is 3 bytes long (`0f 94 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 492, line 81: `movzx eax, al`

*make it 32 bits wide*

```text
(gdb) x/i $rip
=> 0x7ff68093149b <main.main_Thing+8>:    movzx  eax,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68093149e     <main.main_Thing+11>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x206              [ PF IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc0f0           8110320                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It takes the small number `0` from `al` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rip` was `0x7ff68093149b` and is now `0x7ff68093149e`. The instruction is 3 bytes long (`0f b6 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 492, line 82: `add ebx, eax`

*count it*

```text
(gdb) x/i $rip
=> 0x7ff68093149e <main.main_Thing+11>:    add    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314a0     <main.main_Thing+13>
  rbx 0x1                1                      r9  0x7b0070           8061040              * eflags 0x202              [ IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc0f0           8110320                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `ebx` held `1`. `eax` holds `0`. The processor calculates 1 + 0 = 1 and puts the result into `ebx`.
- **Registers:**  `rip` was `0x7ff68093149e` and is now `0x7ff6809314a0`. The instruction is 2 bytes long (`01 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 492, line 83: `add r10, Place_size`

*go to the next thing*

```text
(gdb) x/i $rip
=> 0x7ff6809314a0 <main.main_Thing+13>:    add    r10,0x14
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314a4     <main.main_Thing+17>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x202              [ IF ]
  rcx 0x7c5e56           8150614              * r10 0x7bc104           8110340                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `r10` held 8110320 (in hex `0x7bc0f0`). The processor calculates 8110320 + 20 = 8110340 and puts the result into `r10`.
- **Registers:**  `r10` was `0x7bc0f0` and is now `0x7bc104`. `rip` was `0x7ff6809314a0` and is now `0x7ff6809314a4`. The instruction is 4 bytes long (`49 83 c2 14`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 492, line 84: `dec r11d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff6809314a4 <main.main_Thing+17>:    dec    r11d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314a7     <main.main_Thing+20>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x202              [ IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc104           8110340                cs     0x33               51
  rdx 0x7bc104           8110340              * r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `r11d` held `2`. `dec` subtracts 1, and now it holds `1`.
- **Registers:**  `r11` was `0x2` and is now `0x1`. `rip` was `0x7ff6809314a4` and is now `0x7ff6809314a7`. The instruction is 3 bytes long (`41 ff cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 492, line 85: `jnz .main_Thing`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6809314a7 <main.main_Thing+20>:    jne    0x7ff680931493 <main.main_Thing>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff680931493     <main.main_Thing>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x202              [ IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc104           8110340                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Thing`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6809314a7` and is now `0x7ff680931493`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 492, line 79: `cmp dword [r10+Place.type], 1`

*is it the start of the player?*

```text
(gdb) x/i $rip
=> 0x7ff680931493 <main.main_Thing>:    cmp    DWORD PTR [r10+0xc],0x1
(gdb) x/4xb 0x7bc110
0x7bc110:    0xec    0x07    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff680931498     <main.main_Thing+5>
  rbx 0x1                1                      r9  0x7b0070           8061040              * eflags 0x206              [ PF IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc104           8110340                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
(gdb) x/4xb 0x7bc110
0x7bc110:    0xec    0x07    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds 8110340 (in hex `0x7bc104`). It calculates `r10+0xc` and gets `0x7bc110`. `cmp` compares the memory at `[r10+Place.type]`, which holds 2028 (in hex `0x7ec`), with the number `1`. Secretly it subtracts: 2028 − 1 = 2027. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff680931493` and is now `0x7ff680931498`. The instruction is 5 bytes long (`41 83 7a 0c 01`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7bc110`: `ec 07 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 2028 (in hex `0x7ec`).

#### Step 80 of 492, line 80: `sete al`

*1 if it is*

```text
(gdb) x/i $rip
=> 0x7ff680931498 <main.main_Thing+5>:    sete   al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68093149b     <main.main_Thing+8>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x206              [ PF IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc104           8110340                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is no, so `al` becomes 0.
- **Registers:**  `rip` was `0x7ff680931498` and is now `0x7ff68093149b`. The instruction is 3 bytes long (`0f 94 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 492, line 81: `movzx eax, al`

*make it 32 bits wide*

```text
(gdb) x/i $rip
=> 0x7ff68093149b <main.main_Thing+8>:    movzx  eax,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68093149e     <main.main_Thing+11>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x206              [ PF IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc104           8110340                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It takes the small number `0` from `al` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rip` was `0x7ff68093149b` and is now `0x7ff68093149e`. The instruction is 3 bytes long (`0f b6 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 492, line 82: `add ebx, eax`

*count it*

```text
(gdb) x/i $rip
=> 0x7ff68093149e <main.main_Thing+11>:    add    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314a0     <main.main_Thing+13>
  rbx 0x1                1                      r9  0x7b0070           8061040              * eflags 0x202              [ IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc104           8110340                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `ebx` held `1`. `eax` holds `0`. The processor calculates 1 + 0 = 1 and puts the result into `ebx`.
- **Registers:**  `rip` was `0x7ff68093149e` and is now `0x7ff6809314a0`. The instruction is 2 bytes long (`01 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 492, line 83: `add r10, Place_size`

*go to the next thing*

```text
(gdb) x/i $rip
=> 0x7ff6809314a0 <main.main_Thing+13>:    add    r10,0x14
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314a4     <main.main_Thing+17>
  rbx 0x1                1                      r9  0x7b0070           8061040              * eflags 0x206              [ PF IF ]
  rcx 0x7c5e56           8150614              * r10 0x7bc118           8110360                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `r10` held 8110340 (in hex `0x7bc104`). The processor calculates 8110340 + 20 = 8110360 and puts the result into `r10`.
- **Registers:**  `r10` was `0x7bc104` and is now `0x7bc118`. `rip` was `0x7ff6809314a0` and is now `0x7ff6809314a4`. The instruction is 4 bytes long (`49 83 c2 14`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 492, line 84: `dec r11d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff6809314a4 <main.main_Thing+17>:    dec    r11d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314a7     <main.main_Thing+20>
  rbx 0x1                1                      r9  0x7b0070           8061040              * eflags 0x246              [ PF ZF IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc118           8110360                cs     0x33               51
  rdx 0x7bc104           8110340              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `r11d` held `1`. `dec` subtracts 1, and now it holds `0`.
- **Registers:**  `r11` was `0x1` and is now `0x0`. `rip` was `0x7ff6809314a4` and is now `0x7ff6809314a7`. The instruction is 3 bytes long (`41 ff cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 85 of 492, line 85: `jnz .main_Thing`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6809314a7 <main.main_Thing+20>:    jne    0x7ff680931493 <main.main_Thing>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314a9     <main.main_Thing+22>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x246              [ PF ZF IF ]
  rcx 0x7c5e56           8150614                r10 0x7bc118           8110360                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6809314a7` and is now `0x7ff6809314a9`. The instruction is 2 bytes long (`75 ea`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 86 of 492, line 86: `lea rcx, [Form_Start]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6809314a9 <main.main_Thing+22>:    lea    rcx,[rip+0x119b81]        # 0x7ff680a4b031 <Known_End>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314b0     <main.main_Thing+29>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff680a4b031     140696696959025        r10 0x7bc118           8110360                cs     0x33               51
  rdx 0x7bc104           8110340                r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff680a4b031` goes into `rcx`. This is the address of `Form_Start`.
- **Registers:**  `rcx` was `0x7c5e56` and is now `0x7ff680a4b031`. `rip` was `0x7ff6809314a9` and is now `0x7ff6809314b0`. The instruction is 7 bytes long (`48 8d 0d 81 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 492, line 87: `mov edx, ebx`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff6809314b0 <main.main_Thing+29>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314b2     <main.main_Thing+31>
  rbx 0x1                1                      r9  0x7b0070           8061040                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff680a4b031     140696696959025        r10 0x7bc118           8110360                cs     0x33               51
* rdx 0x1                1                      r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `1`. Before, `edx` held `0x7bc104`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7bc104` and is now `0x1`. `rip` was `0x7ff6809314b0` and is now `0x7ff6809314b2`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 492, line 88: `call printf`

*show the line*

```text
(gdb) x/i $rip
=> 0x7ff6809314b2 <main.main_Thing+31>:    call   0x7ff680a49c10 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314b7     <main.main_Thing+36>
  rbx 0x1                1                    * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x18`. `rcx` was `0x7ff680a4b031` and is now `0x5ffda0`. `rdx` was `0x1` and is now `0x10000`. `r9` was `0x7b0070` and is now `0x2042`. `r10` was `0x7bc118` and is now `0x5ffa6f`. `r11` was `0x0` and is now `0x5ffca0`. `rip` was `0x7ff6809314b2` and is now `0x7ff6809314b7`. The instruction is 5 bytes long (`e8 59 87 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 89 of 492, line 89: `xor ebx, ebx`

*no exit so far*

```text
(gdb) x/i $rip
=> 0x7ff6809314b7 <main.main_Thing+36>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314b9     <main.main_Thing+38>
* rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff680a4b000     140696696958976        ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held `1`.
- **Registers:**  `rbx` was `0x1` and is now `0x0`. `rip` was `0x7ff6809314b7` and is now `0x7ff6809314b9`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 492, line 90: `xor r12d, r12d`

*nothing strange so far*

```text
(gdb) x/i $rip
=> 0x7ff6809314b9 <main.main_Thing+38>:    xor    r12d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314bc     <main.main_Thing+41>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r12d`. Before, it held `0x80a4b000`.
- **Registers:**  `r12` was `0x7ff680a4b000` and is now `0x0`. `rip` was `0x7ff6809314b9` and is now `0x7ff6809314bc`. The instruction is 3 bytes long (`45 31 e4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 492, line 91: `mov r10, [Line_List+List.items]`

*begin with the first line*

```text
(gdb) x/i $rip
=> 0x7ff6809314bc <main.main_Thing+41>:    mov    r10,QWORD PTR [rip+0x11ceb5]        # 0x7ff680a4e378 <Line_List+16>
(gdb) x/8xb 0x7ff680a4e378
0x7ff680a4e378 <Line_List+16>:    0x10    0x77    0x7c    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314c3     <main.main_Thing+48>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848              * r10 0x7c7710           8156944                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
(gdb) x/8xb 0x7ff680a4e378
0x7ff680a4e378 <Line_List+16>:    0x10    0x77    0x7c    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff680a4e378`. It copies 8 bytes from the memory at `[Line_List+List.items]` into `r10`. The number is 8156944 (in hex `0x7c7710`). Before, `r10` held `0x5ffa6f`. That old number is gone now. The memory at `[Line_List+List.items]` still holds its number, because `mov` only copies.
- **Registers:**  `r10` was `0x5ffa6f` and is now `0x7c7710`. `rip` was `0x7ff6809314bc` and is now `0x7ff6809314c3`. The instruction is 7 bytes long (`4c 8b 15 b5 ce 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff680a4e378`: `10 77 7c 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 8156944 (in hex `0x7c7710`).

#### Step 92 of 492, line 92: `mov r11d, [Line_List+List.count]`

*load the number of lines*

```text
(gdb) x/i $rip
=> 0x7ff6809314c3 <main.main_Thing+48>:    mov    r11d,DWORD PTR [rip+0x11ceb6]        # 0x7ff680a4e380 <Line_List+24>
(gdb) x/4xb 0x7ff680a4e380
0x7ff680a4e380 <Line_List+24>:    0x23    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314ca     <main.main_Line>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c7710           8156944                cs     0x33               51
  rdx 0x10000            65536                * r11 0x23               35                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
(gdb) x/4xb 0x7ff680a4e380
0x7ff680a4e380 <Line_List+24>:    0x23    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff680a4e380`. It copies 4 bytes from the memory at `[Line_List+List.count]` into `r11d`. The number is 35 (in hex `0x23`). Before, `r11d` held `0x5ffca0`. That old number is gone now. The memory at `[Line_List+List.count]` still holds its number, because `mov` only copies. `r11d` is the lower half of `r11`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r11` was `0x5ffca0` and is now `0x23`. `rip` was `0x7ff6809314c3` and is now `0x7ff6809314ca`. The instruction is 7 bytes long (`44 8b 1d b6 ce 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff680a4e380`: `23 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 35 (in hex `0x23`).

#### Step 93 of 492, line 94: `mov eax, [r10+Line.action]`

*load its action*

```text
(gdb) x/i $rip
=> 0x7ff6809314ca <main.main_Line>:    mov    eax,DWORD PTR [r10+0x14]
(gdb) x/4xb 0x7c7724
0x7c7724:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314ce     <main.main_Line+4>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c7710           8156944                cs     0x33               51
  rdx 0x10000            65536                  r11 0x23               35                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
(gdb) x/4xb 0x7c7724
0x7c7724:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds 8156944 (in hex `0x7c7710`). It calculates `r10+0x14` and gets `0x7c7724`. It copies 4 bytes from the memory at `[r10+Line.action]` into `eax`. The number is `0`. Before, `eax` held 24 (in hex `0x18`). That old number is gone now. The memory at `[r10+Line.action]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x18` and is now `0x0`. `rip` was `0x7ff6809314ca` and is now `0x7ff6809314ce`. The instruction is 4 bytes long (`41 8b 42 14`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7c7724`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 94 of 492, line 95: `cmp eax, 11`

*is it the exit?*

```text
(gdb) x/i $rip
=> 0x7ff6809314ce <main.main_Line+4>:    cmp    eax,0xb
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314d1     <main.main_Line+7>
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c7710           8156944                cs     0x33               51
  rdx 0x10000            65536                  r11 0x23               35                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `cmp` compares `eax`, which holds `0`, with the number 11 (in hex `0xb`). Secretly it subtracts: 0 − 11 = -11. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6809314ce` and is now `0x7ff6809314d1`. The instruction is 3 bytes long (`83 f8 0b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** **`ZF=0`** **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 95 of 492, line 96: `jne .main_Look`

*branch if not*

```text
(gdb) x/i $rip
=> 0x7ff6809314d1 <main.main_Line+7>:    jne    0x7ff6809314d5 <main.main_Look>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6809314d5     <main.main_Look>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c7710           8156944                cs     0x33               51
  rdx 0x10000            65536                  r11 0x23               35                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Look`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6809314d1` and is now `0x7ff6809314d5`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 96 of 492, line 99: `lea r8, [Known]`

*begin with the first action*

```text
(gdb) x/i $rip
=> 0x7ff6809314d5 <main.main_Look>:    lea    r8,[rip+0x119b41]        # 0x7ff680a4b01d <Known>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314dc     <main.main_Look+7>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c7710           8156944                cs     0x33               51
  rdx 0x10000            65536                  r11 0x23               35                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff680a4b01d` goes into `r8`. This is the address of `Known`.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x7ff680a4b01d`. `rip` was `0x7ff6809314d5` and is now `0x7ff6809314dc`. The instruction is 7 bytes long (`4c 8d 05 41 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 97 of 492, line 100: `lea r9, [Known_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff6809314dc <main.main_Look+7>:    lea    r9,[rip+0x119b4e]        # 0x7ff680a4b031 <Known_End>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314e3     <main.main_Compare>
  rbx 0x0                0                    * r9  0x7ff680a4b031     140696696959025        eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c7710           8156944                cs     0x33               51
  rdx 0x10000            65536                  r11 0x23               35                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff680a4b031` goes into `r9`. This is the address of `Form_Start`.
- **Registers:**  `r9` was `0x2042` and is now `0x7ff680a4b031`. `rip` was `0x7ff6809314dc` and is now `0x7ff6809314e3`. The instruction is 7 bytes long (`4c 8d 0d 4e 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 98 of 492, line 102: `cmp [r8], eax`

*is it this one?*

```text
(gdb) x/i $rip
=> 0x7ff6809314e3 <main.main_Compare>:    cmp    DWORD PTR [r8],eax
(gdb) x/4xb 0x7ff680a4b01d
0x7ff680a4b01d <Known>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314e6     <main.main_Compare+…
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025      * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c7710           8156944                cs     0x33               51
  rdx 0x10000            65536                  r11 0x23               35                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
(gdb) x/4xb 0x7ff680a4b01d
0x7ff680a4b01d <Known>:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r8` holds `0x7ff680a4b01d`. That is the address: `0x7ff680a4b01d`. That is the place that we call `Known`. `cmp` compares the memory at `[r8]`, which holds `0`, with `eax`, which holds `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6809314e3` and is now `0x7ff6809314e6`. The instruction is 3 bytes long (`41 39 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff680a4b01d` (`Known`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 99 of 492, line 103: `je .main_Next`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff6809314e6 <main.main_Compare+3>:    je     0x7ff6809314f4 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314f4     <main.main_Next>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025        eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c7710           8156944                cs     0x33               51
  rdx 0x10000            65536                  r11 0x23               35                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6809314e6` and is now `0x7ff6809314f4`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 100 of 492, line 109: `add r10, Line_size`

*go to the next line*

```text
(gdb) x/i $rip
=> 0x7ff6809314f4 <main.main_Next>:    add    r10,0x30
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314f8     <main.main_Next+4>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025      * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848              * r10 0x7c7740           8156992                cs     0x33               51
  rdx 0x10000            65536                  r11 0x23               35                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `r10` held 8156944 (in hex `0x7c7710`). The processor calculates 8156944 + 48 = 8156992 and puts the result into `r10`.
- **Registers:**  `r10` was `0x7c7710` and is now `0x7c7740`. `rip` was `0x7ff6809314f4` and is now `0x7ff6809314f8`. The instruction is 4 bytes long (`49 83 c2 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 101 of 492, line 110: `dec r11d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff6809314f8 <main.main_Next+4>:    dec    r11d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314fb     <main.main_Next+7>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025      * eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c7740           8156992                cs     0x33               51
  rdx 0x10000            65536                * r11 0x22               34                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `r11d` held 35 (in hex `0x23`). `dec` subtracts 1, and now it holds 34 (in hex `0x22`).
- **Registers:**  `r11` was `0x23` and is now `0x22`. `rip` was `0x7ff6809314f8` and is now `0x7ff6809314fb`. The instruction is 3 bytes long (`41 ff cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 102 of 492, line 111: `jnz .main_Line`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6809314fb <main.main_Next+7>:    jne    0x7ff6809314ca <main.main_Line>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314ca     <main.main_Line>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025        eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c7740           8156992                cs     0x33               51
  rdx 0x10000            65536                  r11 0x22               34                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Line`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6809314fb` and is now `0x7ff6809314ca`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 103 of 492, line 94: `mov eax, [r10+Line.action]`

*load its action*

```text
(gdb) x/i $rip
=> 0x7ff6809314ca <main.main_Line>:    mov    eax,DWORD PTR [r10+0x14]
(gdb) x/4xb 0x7c7754
0x7c7754:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314ce     <main.main_Line+4>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025        eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c7740           8156992                cs     0x33               51
  rdx 0x10000            65536                  r11 0x22               34                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
(gdb) x/4xb 0x7c7754
0x7c7754:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds 8156992 (in hex `0x7c7740`). It calculates `r10+0x14` and gets `0x7c7754`. It copies 4 bytes from the memory at `[r10+Line.action]` into `eax`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. The memory at `[r10+Line.action]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff6809314ca` and is now `0x7ff6809314ce`. The instruction is 4 bytes long (`41 8b 42 14`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7c7754`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 104 of 492, line 95: `cmp eax, 11`

*is it the exit?*

```text
(gdb) x/i $rip
=> 0x7ff6809314ce <main.main_Line+4>:    cmp    eax,0xb
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314d1     <main.main_Line+7>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025      * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c7740           8156992                cs     0x33               51
  rdx 0x10000            65536                  r11 0x22               34                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `cmp` compares `eax`, which holds `0`, with the number 11 (in hex `0xb`). Secretly it subtracts: 0 − 11 = -11. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6809314ce` and is now `0x7ff6809314d1`. The instruction is 3 bytes long (`83 f8 0b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 105 of 492, line 96: `jne .main_Look`

*branch if not*

```text
(gdb) x/i $rip
=> 0x7ff6809314d1 <main.main_Line+7>:    jne    0x7ff6809314d5 <main.main_Look>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314d5     <main.main_Look>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025        eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c7740           8156992                cs     0x33               51
  rdx 0x10000            65536                  r11 0x22               34                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Look`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6809314d1` and is now `0x7ff6809314d5`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 106 of 492, line 99: `lea r8, [Known]`

*begin with the first action*

```text
(gdb) x/i $rip
=> 0x7ff6809314d5 <main.main_Look>:    lea    r8,[rip+0x119b41]        # 0x7ff680a4b01d <Known>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314dc     <main.main_Look+7>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025        eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c7740           8156992                cs     0x33               51
  rdx 0x10000            65536                  r11 0x22               34                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff680a4b01d` goes into `r8`. This is the address of `Known`.
- **Registers:**  `rip` was `0x7ff6809314d5` and is now `0x7ff6809314dc`. The instruction is 7 bytes long (`4c 8d 05 41 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 107 of 492, line 100: `lea r9, [Known_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff6809314dc <main.main_Look+7>:    lea    r9,[rip+0x119b4e]        # 0x7ff680a4b031 <Known_End>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314e3     <main.main_Compare>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025        eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c7740           8156992                cs     0x33               51
  rdx 0x10000            65536                  r11 0x22               34                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff680a4b031` goes into `r9`. This is the address of `Form_Start`.
- **Registers:**  `rip` was `0x7ff6809314dc` and is now `0x7ff6809314e3`. The instruction is 7 bytes long (`4c 8d 0d 4e 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 108 of 492, line 102: `cmp [r8], eax`

*is it this one?*

```text
(gdb) x/i $rip
=> 0x7ff6809314e3 <main.main_Compare>:    cmp    DWORD PTR [r8],eax
(gdb) x/4xb 0x7ff680a4b01d
0x7ff680a4b01d <Known>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314e6     <main.main_Compare+…
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025      * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c7740           8156992                cs     0x33               51
  rdx 0x10000            65536                  r11 0x22               34                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
(gdb) x/4xb 0x7ff680a4b01d
0x7ff680a4b01d <Known>:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r8` holds `0x7ff680a4b01d`. That is the address: `0x7ff680a4b01d`. That is the place that we call `Known`. `cmp` compares the memory at `[r8]`, which holds `0`, with `eax`, which holds `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6809314e3` and is now `0x7ff6809314e6`. The instruction is 3 bytes long (`41 39 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff680a4b01d` (`Known`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 109 of 492, line 103: `je .main_Next`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff6809314e6 <main.main_Compare+3>:    je     0x7ff6809314f4 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314f4     <main.main_Next>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025        eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c7740           8156992                cs     0x33               51
  rdx 0x10000            65536                  r11 0x22               34                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6809314e6` and is now `0x7ff6809314f4`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 110 of 492, line 109: `add r10, Line_size`

*go to the next line*

```text
(gdb) x/i $rip
=> 0x7ff6809314f4 <main.main_Next>:    add    r10,0x30
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314f8     <main.main_Next+4>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025      * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848              * r10 0x7c7770           8157040                cs     0x33               51
  rdx 0x10000            65536                  r11 0x22               34                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `r10` held 8156992 (in hex `0x7c7740`). The processor calculates 8156992 + 48 = 8157040 and puts the result into `r10`.
- **Registers:**  `r10` was `0x7c7740` and is now `0x7c7770`. `rip` was `0x7ff6809314f4` and is now `0x7ff6809314f8`. The instruction is 4 bytes long (`49 83 c2 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 111 of 492, line 110: `dec r11d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff6809314f8 <main.main_Next+4>:    dec    r11d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314fb     <main.main_Next+7>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025      * eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c7770           8157040                cs     0x33               51
  rdx 0x10000            65536                * r11 0x21               33                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `r11d` held 34 (in hex `0x22`). `dec` subtracts 1, and now it holds 33 (in hex `0x21`).
- **Registers:**  `r11` was `0x22` and is now `0x21`. `rip` was `0x7ff6809314f8` and is now `0x7ff6809314fb`. The instruction is 3 bytes long (`41 ff cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 112 of 492, line 111: `jnz .main_Line`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6809314fb <main.main_Next+7>:    jne    0x7ff6809314ca <main.main_Line>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314ca     <main.main_Line>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025        eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c7770           8157040                cs     0x33               51
  rdx 0x10000            65536                  r11 0x21               33                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Line`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6809314fb` and is now `0x7ff6809314ca`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 113 of 492, line 94: `mov eax, [r10+Line.action]`

*load its action*

```text
(gdb) x/i $rip
=> 0x7ff6809314ca <main.main_Line>:    mov    eax,DWORD PTR [r10+0x14]
(gdb) x/4xb 0x7c7784
0x7c7784:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314ce     <main.main_Line+4>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025        eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c7770           8157040                cs     0x33               51
  rdx 0x10000            65536                  r11 0x21               33                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
(gdb) x/4xb 0x7c7784
0x7c7784:    0x01    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds 8157040 (in hex `0x7c7770`). It calculates `r10+0x14` and gets `0x7c7784`. It copies 4 bytes from the memory at `[r10+Line.action]` into `eax`. The number is `1`. Before, `eax` held `0`. That old number is gone now. The memory at `[r10+Line.action]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x7ff6809314ca` and is now `0x7ff6809314ce`. The instruction is 4 bytes long (`41 8b 42 14`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7c7784`: `01 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 114 of 492, line 95: `cmp eax, 11`

*is it the exit?*

```text
(gdb) x/i $rip
=> 0x7ff6809314ce <main.main_Line+4>:    cmp    eax,0xb
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314d1     <main.main_Line+7>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025      * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c7770           8157040                cs     0x33               51
  rdx 0x10000            65536                  r11 0x21               33                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `cmp` compares `eax`, which holds `1`, with the number 11 (in hex `0xb`). Secretly it subtracts: 1 − 11 = -10. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6809314ce` and is now `0x7ff6809314d1`. The instruction is 3 bytes long (`83 f8 0b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 115 of 492, line 96: `jne .main_Look`

*branch if not*

```text
(gdb) x/i $rip
=> 0x7ff6809314d1 <main.main_Line+7>:    jne    0x7ff6809314d5 <main.main_Look>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314d5     <main.main_Look>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025        eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c7770           8157040                cs     0x33               51
  rdx 0x10000            65536                  r11 0x21               33                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Look`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6809314d1` and is now `0x7ff6809314d5`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 116 of 492, line 99: `lea r8, [Known]`

*begin with the first action*

```text
(gdb) x/i $rip
=> 0x7ff6809314d5 <main.main_Look>:    lea    r8,[rip+0x119b41]        # 0x7ff680a4b01d <Known>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314dc     <main.main_Look+7>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025        eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c7770           8157040                cs     0x33               51
  rdx 0x10000            65536                  r11 0x21               33                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff680a4b01d` goes into `r8`. This is the address of `Known`.
- **Registers:**  `rip` was `0x7ff6809314d5` and is now `0x7ff6809314dc`. The instruction is 7 bytes long (`4c 8d 05 41 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 117 of 492, line 100: `lea r9, [Known_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff6809314dc <main.main_Look+7>:    lea    r9,[rip+0x119b4e]        # 0x7ff680a4b031 <Known_End>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314e3     <main.main_Compare>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025        eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c7770           8157040                cs     0x33               51
  rdx 0x10000            65536                  r11 0x21               33                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff680a4b031` goes into `r9`. This is the address of `Form_Start`.
- **Registers:**  `rip` was `0x7ff6809314dc` and is now `0x7ff6809314e3`. The instruction is 7 bytes long (`4c 8d 0d 4e 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 118 of 492, line 102: `cmp [r8], eax`

*is it this one?*

```text
(gdb) x/i $rip
=> 0x7ff6809314e3 <main.main_Compare>:    cmp    DWORD PTR [r8],eax
(gdb) x/4xb 0x7ff680a4b01d
0x7ff680a4b01d <Known>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314e6     <main.main_Compare+…
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025        eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c7770           8157040                cs     0x33               51
  rdx 0x10000            65536                  r11 0x21               33                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
(gdb) x/4xb 0x7ff680a4b01d
0x7ff680a4b01d <Known>:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r8` holds `0x7ff680a4b01d`. That is the address: `0x7ff680a4b01d`. That is the place that we call `Known`. `cmp` compares the memory at `[r8]`, which holds `0`, with `eax`, which holds `1`. Secretly it subtracts: 0 − 1 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6809314e3` and is now `0x7ff6809314e6`. The instruction is 3 bytes long (`41 39 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff680a4b01d` (`Known`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 119 of 492, line 103: `je .main_Next`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff6809314e6 <main.main_Compare+3>:    je     0x7ff6809314f4 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314e8     <main.main_Compare+…
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025        eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c7770           8157040                cs     0x33               51
  rdx 0x10000            65536                  r11 0x21               33                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6809314e6` and is now `0x7ff6809314e8`. The instruction is 2 bytes long (`74 0c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 120 of 492, line 104: `add r8, 4`

*go to the next action*

```text
(gdb) x/i $rip
=> 0x7ff6809314e8 <main.main_Compare+5>:    add    r8,0x4
(gdb) stepi
(gdb) info registers
  rax 0x1                1                    * r8  0x7ff680a4b021     140696696959009      * rip    0x7ff6809314ec     <main.main_Compare+…
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025      * eflags 0x216              [ PF AF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c7770           8157040                cs     0x33               51
  rdx 0x10000            65536                  r11 0x21               33                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `r8` held `0x7ff680a4b01d`. The processor calculates 0x7ff680a4b01d + 4 = 0x7ff680a4b021 and puts the result into `r8`.
- **Registers:**  `r8` was `0x7ff680a4b01d` and is now `0x7ff680a4b021`. `rip` was `0x7ff6809314e8` and is now `0x7ff6809314ec`. The instruction is 4 bytes long (`49 83 c0 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=1` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 121 of 492, line 105: `cmp r8, r9`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x7ff6809314ec <main.main_Compare+9>:    cmp    r8,r9
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ff680a4b021     140696696959009      * rip    0x7ff6809314ef     <main.main_Compare+…
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025      * eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c7770           8157040                cs     0x33               51
  rdx 0x10000            65536                  r11 0x21               33                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `cmp` compares `r8`, which holds `0x7ff680a4b021`, with `r9`, which holds `0x7ff680a4b031`. Secretly it subtracts: 0x7ff680a4b021 − 0x7ff680a4b031 = -16. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6809314ec` and is now `0x7ff6809314ef`. The instruction is 3 bytes long (`4d 39 c8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=0`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 122 of 492, line 106: `jb .main_Compare`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6809314ef <main.main_Compare+12>:    jb     0x7ff6809314e3 <main.main_Compare>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ff680a4b021     140696696959009      * rip    0x7ff6809314e3     <main.main_Compare>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025        eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c7770           8157040                cs     0x33               51
  rdx 0x10000            65536                  r11 0x21               33                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Compare`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6809314ef` and is now `0x7ff6809314e3`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 123 of 492, line 102: `cmp [r8], eax`

*is it this one?*

```text
(gdb) x/i $rip
=> 0x7ff6809314e3 <main.main_Compare>:    cmp    DWORD PTR [r8],eax
(gdb) x/4xb 0x7ff680a4b021
0x7ff680a4b021 <Known+4>:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ff680a4b021     140696696959009      * rip    0x7ff6809314e6     <main.main_Compare+…
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025      * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c7770           8157040                cs     0x33               51
  rdx 0x10000            65536                  r11 0x21               33                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
(gdb) x/4xb 0x7ff680a4b021
0x7ff680a4b021 <Known+4>:    0x01    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r8` holds `0x7ff680a4b021`. That is the address: `0x7ff680a4b021`. That is the place that we call `Known+4`. `cmp` compares the memory at `[r8]`, which holds `1`, with `eax`, which holds `1`. Secretly it subtracts: 1 − 1 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6809314e3` and is now `0x7ff6809314e6`. The instruction is 3 bytes long (`41 39 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff680a4b021` (`Known+4`): `01 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 124 of 492, line 103: `je .main_Next`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff6809314e6 <main.main_Compare+3>:    je     0x7ff6809314f4 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ff680a4b021     140696696959009      * rip    0x7ff6809314f4     <main.main_Next>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025        eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c7770           8157040                cs     0x33               51
  rdx 0x10000            65536                  r11 0x21               33                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6809314e6` and is now `0x7ff6809314f4`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 125 of 492, line 109: `add r10, Line_size`

*go to the next line*

```text
(gdb) x/i $rip
=> 0x7ff6809314f4 <main.main_Next>:    add    r10,0x30
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ff680a4b021     140696696959009      * rip    0x7ff6809314f8     <main.main_Next+4>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025      * eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848              * r10 0x7c77a0           8157088                cs     0x33               51
  rdx 0x10000            65536                  r11 0x21               33                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `r10` held 8157040 (in hex `0x7c7770`). The processor calculates 8157040 + 48 = 8157088 and puts the result into `r10`.
- **Registers:**  `r10` was `0x7c7770` and is now `0x7c77a0`. `rip` was `0x7ff6809314f4` and is now `0x7ff6809314f8`. The instruction is 4 bytes long (`49 83 c2 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 126 of 492, line 110: `dec r11d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff6809314f8 <main.main_Next+4>:    dec    r11d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ff680a4b021     140696696959009      * rip    0x7ff6809314fb     <main.main_Next+7>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025      * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x7c77a0           8157088                cs     0x33               51
  rdx 0x10000            65536                * r11 0x20               32                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `r11d` held 33 (in hex `0x21`). `dec` subtracts 1, and now it holds 32 (in hex `0x20`).
- **Registers:**  `r11` was `0x21` and is now `0x20`. `rip` was `0x7ff6809314f8` and is now `0x7ff6809314fb`. The instruction is 3 bytes long (`41 ff cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 127 of 492, line 111: `jnz .main_Line`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6809314fb <main.main_Next+7>:    jne    0x7ff6809314ca <main.main_Line>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ff680a4b021     140696696959009      * rip    0x7ff6809314ca     <main.main_Line>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025        eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x7c77a0           8157088                cs     0x33               51
  rdx 0x10000            65536                  r11 0x20               32                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Line`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6809314fb` and is now `0x7ff6809314ca`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 128 of 492, line 94: `mov eax, [r10+Line.action]`

*load its action*

```text
(gdb) x/i $rip
=> 0x7ff6809314ca <main.main_Line>:    mov    eax,DWORD PTR [r10+0x14]
(gdb) x/4xb 0x7c77b4
0x7c77b4:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ff680a4b021     140696696959009      * rip    0x7ff6809314ce     <main.main_Line+4>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025        eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x7c77a0           8157088                cs     0x33               51
  rdx 0x10000            65536                  r11 0x20               32                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
(gdb) x/4xb 0x7c77b4
0x7c77b4:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds 8157088 (in hex `0x7c77a0`). It calculates `r10+0x14` and gets `0x7c77b4`. It copies 4 bytes from the memory at `[r10+Line.action]` into `eax`. The number is `0`. Before, `eax` held `1`. That old number is gone now. The memory at `[r10+Line.action]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff6809314ca` and is now `0x7ff6809314ce`. The instruction is 4 bytes long (`41 8b 42 14`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7c77b4`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 129 of 492, line 95: `cmp eax, 11`

*is it the exit?*

```text
(gdb) x/i $rip
=> 0x7ff6809314ce <main.main_Line+4>:    cmp    eax,0xb
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ff680a4b021     140696696959009      * rip    0x7ff6809314d1     <main.main_Line+7>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025      * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c77a0           8157088                cs     0x33               51
  rdx 0x10000            65536                  r11 0x20               32                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `cmp` compares `eax`, which holds `0`, with the number 11 (in hex `0xb`). Secretly it subtracts: 0 − 11 = -11. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6809314ce` and is now `0x7ff6809314d1`. The instruction is 3 bytes long (`83 f8 0b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 130 of 492, line 96: `jne .main_Look`

*branch if not*

```text
(gdb) x/i $rip
=> 0x7ff6809314d1 <main.main_Line+7>:    jne    0x7ff6809314d5 <main.main_Look>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ff680a4b021     140696696959009      * rip    0x7ff6809314d5     <main.main_Look>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025        eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c77a0           8157088                cs     0x33               51
  rdx 0x10000            65536                  r11 0x20               32                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Look`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6809314d1` and is now `0x7ff6809314d5`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 131 of 492, line 99: `lea r8, [Known]`

*begin with the first action*

```text
(gdb) x/i $rip
=> 0x7ff6809314d5 <main.main_Look>:    lea    r8,[rip+0x119b41]        # 0x7ff680a4b01d <Known>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314dc     <main.main_Look+7>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025        eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c77a0           8157088                cs     0x33               51
  rdx 0x10000            65536                  r11 0x20               32                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff680a4b01d` goes into `r8`. This is the address of `Known`.
- **Registers:**  `r8` was `0x7ff680a4b021` and is now `0x7ff680a4b01d`. `rip` was `0x7ff6809314d5` and is now `0x7ff6809314dc`. The instruction is 7 bytes long (`4c 8d 05 41 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 132 of 492, line 100: `lea r9, [Known_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff6809314dc <main.main_Look+7>:    lea    r9,[rip+0x119b4e]        # 0x7ff680a4b031 <Known_End>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314e3     <main.main_Compare>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025        eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c77a0           8157088                cs     0x33               51
  rdx 0x10000            65536                  r11 0x20               32                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff680a4b031` goes into `r9`. This is the address of `Form_Start`.
- **Registers:**  `rip` was `0x7ff6809314dc` and is now `0x7ff6809314e3`. The instruction is 7 bytes long (`4c 8d 0d 4e 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 133 of 492, line 102: `cmp [r8], eax`

*is it this one?*

```text
(gdb) x/i $rip
=> 0x7ff6809314e3 <main.main_Compare>:    cmp    DWORD PTR [r8],eax
(gdb) x/4xb 0x7ff680a4b01d
0x7ff680a4b01d <Known>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314e6     <main.main_Compare+…
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025      * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c77a0           8157088                cs     0x33               51
  rdx 0x10000            65536                  r11 0x20               32                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
(gdb) x/4xb 0x7ff680a4b01d
0x7ff680a4b01d <Known>:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r8` holds `0x7ff680a4b01d`. That is the address: `0x7ff680a4b01d`. That is the place that we call `Known`. `cmp` compares the memory at `[r8]`, which holds `0`, with `eax`, which holds `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6809314e3` and is now `0x7ff6809314e6`. The instruction is 3 bytes long (`41 39 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff680a4b01d` (`Known`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 134 of 492, line 103: `je .main_Next`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff6809314e6 <main.main_Compare+3>:    je     0x7ff6809314f4 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314f4     <main.main_Next>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025        eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c77a0           8157088                cs     0x33               51
  rdx 0x10000            65536                  r11 0x20               32                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6809314e6` and is now `0x7ff6809314f4`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 135 of 492, line 109: `add r10, Line_size`

*go to the next line*

```text
(gdb) x/i $rip
=> 0x7ff6809314f4 <main.main_Next>:    add    r10,0x30
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314f8     <main.main_Next+4>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025      * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848              * r10 0x7c77d0           8157136                cs     0x33               51
  rdx 0x10000            65536                  r11 0x20               32                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `r10` held 8157088 (in hex `0x7c77a0`). The processor calculates 8157088 + 48 = 8157136 and puts the result into `r10`.
- **Registers:**  `r10` was `0x7c77a0` and is now `0x7c77d0`. `rip` was `0x7ff6809314f4` and is now `0x7ff6809314f8`. The instruction is 4 bytes long (`49 83 c2 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 136 of 492, line 110: `dec r11d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff6809314f8 <main.main_Next+4>:    dec    r11d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314fb     <main.main_Next+7>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025      * eflags 0x212              [ AF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c77d0           8157136                cs     0x33               51
  rdx 0x10000            65536                * r11 0x1f               31                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `r11d` held 32 (in hex `0x20`). `dec` subtracts 1, and now it holds 31 (in hex `0x1f`).
- **Registers:**  `r11` was `0x20` and is now `0x1f`. `rip` was `0x7ff6809314f8` and is now `0x7ff6809314fb`. The instruction is 3 bytes long (`41 ff cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 137 of 492, line 111: `jnz .main_Line`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6809314fb <main.main_Next+7>:    jne    0x7ff6809314ca <main.main_Line>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314ca     <main.main_Line>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025        eflags 0x212              [ AF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c77d0           8157136                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1f               31                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Line`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6809314fb` and is now `0x7ff6809314ca`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 138 of 492, line 94: `mov eax, [r10+Line.action]`

*load its action*

```text
(gdb) x/i $rip
=> 0x7ff6809314ca <main.main_Line>:    mov    eax,DWORD PTR [r10+0x14]
(gdb) x/4xb 0x7c77e4
0x7c77e4:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314ce     <main.main_Line+4>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025        eflags 0x212              [ AF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c77d0           8157136                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1f               31                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
(gdb) x/4xb 0x7c77e4
0x7c77e4:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds 8157136 (in hex `0x7c77d0`). It calculates `r10+0x14` and gets `0x7c77e4`. It copies 4 bytes from the memory at `[r10+Line.action]` into `eax`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. The memory at `[r10+Line.action]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff6809314ca` and is now `0x7ff6809314ce`. The instruction is 4 bytes long (`41 8b 42 14`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7c77e4`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 139 of 492, line 95: `cmp eax, 11`

*is it the exit?*

```text
(gdb) x/i $rip
=> 0x7ff6809314ce <main.main_Line+4>:    cmp    eax,0xb
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314d1     <main.main_Line+7>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025      * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c77d0           8157136                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1f               31                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `cmp` compares `eax`, which holds `0`, with the number 11 (in hex `0xb`). Secretly it subtracts: 0 − 11 = -11. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6809314ce` and is now `0x7ff6809314d1`. The instruction is 3 bytes long (`83 f8 0b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=1` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 140 of 492, line 96: `jne .main_Look`

*branch if not*

```text
(gdb) x/i $rip
=> 0x7ff6809314d1 <main.main_Line+7>:    jne    0x7ff6809314d5 <main.main_Look>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314d5     <main.main_Look>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025        eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c77d0           8157136                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1f               31                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Look`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6809314d1` and is now `0x7ff6809314d5`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 141 of 492, line 99: `lea r8, [Known]`

*begin with the first action*

```text
(gdb) x/i $rip
=> 0x7ff6809314d5 <main.main_Look>:    lea    r8,[rip+0x119b41]        # 0x7ff680a4b01d <Known>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314dc     <main.main_Look+7>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025        eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c77d0           8157136                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1f               31                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff680a4b01d` goes into `r8`. This is the address of `Known`.
- **Registers:**  `rip` was `0x7ff6809314d5` and is now `0x7ff6809314dc`. The instruction is 7 bytes long (`4c 8d 05 41 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 142 of 492, line 100: `lea r9, [Known_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff6809314dc <main.main_Look+7>:    lea    r9,[rip+0x119b4e]        # 0x7ff680a4b031 <Known_End>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314e3     <main.main_Compare>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025        eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c77d0           8157136                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1f               31                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff680a4b031` goes into `r9`. This is the address of `Form_Start`.
- **Registers:**  `rip` was `0x7ff6809314dc` and is now `0x7ff6809314e3`. The instruction is 7 bytes long (`4c 8d 0d 4e 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 143 of 492, line 102: `cmp [r8], eax`

*is it this one?*

```text
(gdb) x/i $rip
=> 0x7ff6809314e3 <main.main_Compare>:    cmp    DWORD PTR [r8],eax
(gdb) x/4xb 0x7ff680a4b01d
0x7ff680a4b01d <Known>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314e6     <main.main_Compare+…
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025      * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c77d0           8157136                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1f               31                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
(gdb) x/4xb 0x7ff680a4b01d
0x7ff680a4b01d <Known>:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r8` holds `0x7ff680a4b01d`. That is the address: `0x7ff680a4b01d`. That is the place that we call `Known`. `cmp` compares the memory at `[r8]`, which holds `0`, with `eax`, which holds `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6809314e3` and is now `0x7ff6809314e6`. The instruction is 3 bytes long (`41 39 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff680a4b01d` (`Known`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 144 of 492, line 103: `je .main_Next`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff6809314e6 <main.main_Compare+3>:    je     0x7ff6809314f4 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314f4     <main.main_Next>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025        eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c77d0           8157136                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1f               31                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6809314e6` and is now `0x7ff6809314f4`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 145 of 492, line 109: `add r10, Line_size`

*go to the next line*

```text
(gdb) x/i $rip
=> 0x7ff6809314f4 <main.main_Next>:    add    r10,0x30
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314f8     <main.main_Next+4>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025      * eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848              * r10 0x7c7800           8157184                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1f               31                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `r10` held 8157136 (in hex `0x7c77d0`). The processor calculates 8157136 + 48 = 8157184 and puts the result into `r10`.
- **Registers:**  `r10` was `0x7c77d0` and is now `0x7c7800`. `rip` was `0x7ff6809314f4` and is now `0x7ff6809314f8`. The instruction is 4 bytes long (`49 83 c2 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 146 of 492, line 110: `dec r11d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff6809314f8 <main.main_Next+4>:    dec    r11d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314fb     <main.main_Next+7>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025        eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c7800           8157184                cs     0x33               51
  rdx 0x10000            65536                * r11 0x1e               30                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `r11d` held 31 (in hex `0x1f`). `dec` subtracts 1, and now it holds 30 (in hex `0x1e`).
- **Registers:**  `r11` was `0x1f` and is now `0x1e`. `rip` was `0x7ff6809314f8` and is now `0x7ff6809314fb`. The instruction is 3 bytes long (`41 ff cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 147 of 492, line 111: `jnz .main_Line`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6809314fb <main.main_Next+7>:    jne    0x7ff6809314ca <main.main_Line>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314ca     <main.main_Line>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025        eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c7800           8157184                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1e               30                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Line`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6809314fb` and is now `0x7ff6809314ca`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 148 of 492, line 94: `mov eax, [r10+Line.action]`

*load its action*

```text
(gdb) x/i $rip
=> 0x7ff6809314ca <main.main_Line>:    mov    eax,DWORD PTR [r10+0x14]
(gdb) x/4xb 0x7c7814
0x7c7814:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314ce     <main.main_Line+4>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025        eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c7800           8157184                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1e               30                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
(gdb) x/4xb 0x7c7814
0x7c7814:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds 8157184 (in hex `0x7c7800`). It calculates `r10+0x14` and gets `0x7c7814`. It copies 4 bytes from the memory at `[r10+Line.action]` into `eax`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. The memory at `[r10+Line.action]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff6809314ca` and is now `0x7ff6809314ce`. The instruction is 4 bytes long (`41 8b 42 14`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7c7814`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 149 of 492, line 95: `cmp eax, 11`

*is it the exit?*

```text
(gdb) x/i $rip
=> 0x7ff6809314ce <main.main_Line+4>:    cmp    eax,0xb
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314d1     <main.main_Line+7>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025      * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c7800           8157184                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1e               30                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** `cmp` compares `eax`, which holds `0`, with the number 11 (in hex `0xb`). Secretly it subtracts: 0 − 11 = -11. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6809314ce` and is now `0x7ff6809314d1`. The instruction is 3 bytes long (`83 f8 0b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 150 of 492, line 96: `jne .main_Look`

*branch if not*

```text
(gdb) x/i $rip
=> 0x7ff6809314d1 <main.main_Line+7>:    jne    0x7ff6809314d5 <main.main_Look>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ff680a4b01d     140696696959005      * rip    0x7ff6809314d5     <main.main_Look>
  rbx 0x0                0                      r9  0x7ff680a4b031     140696696959025        eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x7c7800           8157184                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1e               30                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7b8d30           8097072                es     0x2b               43
  rbp 0x7ff680cc3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7b88c0           8095936                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff680cc3490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000007b0070
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff680cc3490    0x00007ff6809310c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Look`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6809314d1` and is now `0x7ff6809314d5`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 150 of the 492 steps of `check`.** You find all of them in the extra book [73-testmap.pdf](../textbook/steps/73-testmap.pdf).

---

## More Programs

The extra book [73-testmap.pdf](../textbook/steps/73-testmap.pdf) shows the steps of the other programs of this chapter, too: `fair` (498), `known` (561), `size` (252).

[Back to Week 104](WEEK104.md)
