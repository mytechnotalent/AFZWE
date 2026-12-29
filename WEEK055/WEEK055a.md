# Week 55a: Every Line and Every Step in GDB

This is the second notebook of [Week 55](WEEK055.md), *Linked Lists: Data That Points to Data*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `chain.asm`: the source code

```nasm
;
; FILE: chain.asm
;
; DESCRIPTION:
; A chain of numbers on the heap.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern free                                                     ; gives room back to the heap
extern malloc                                                   ; gives room on the heap
extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

struc Node                                                      ; one part of the chain
.next:
  resq      1                                                   ; address of the next one, or 0
.number:
  resd      1                                                   ; what it holds
  alignb    8                                                   ; 4 empty bytes
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
First:
  dq        0                                                   ; address of the first node, or 0
Form:
  db        "%d ", 0                                            ; one number

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Puts a number in front of the chain.
;
; @details Nothing has to be moved. Only two addresses change.
;
; @param   ecx  the number
; @retval  None
;
Add_Front:
.Add_Front_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, ecx                                            ; keep the number
  mov       ecx, Node_size                                      ; load the size of one node
  call      malloc                                              ; ask for a room
  mov       [rax+Node.number], ebx                              ; store the number
  mov       r10, [First]                                        ; load address of the old first one
  mov       [rax+Node.next], r10                                ; it comes behind the new one
  mov       [First], rax                                        ; the new one is the first now
.Add_Front_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Shows all numbers of the chain.
;
; @details It follows the addresses until one is 0.
;
; @param   None
; @retval  None
;
Show_Chain:
.Show_Chain_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, [First]                                        ; begin with the first node
.Show_Chain_Next:
  cmp       rbx, 0                                              ; is this the end?
  je        .Show_Chain_Done                                    ; yes, stop
  lea       rcx, [Form]                                         ; load address of the line
  mov       edx, [rbx+Node.number]                              ; load the number
  call      printf                                              ; show it
  mov       rbx, [rbx+Node.next]                                ; go to the next node
  jmp       .Show_Chain_Next                                    ; repeat
.Show_Chain_Done:
  mov       ecx, 10                                             ; load the letter
  call      putchar                                             ; end the line
.Show_Chain_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Takes a number out of the chain.
;
; @details r12 is the address of the place that points at the node.
;
; @param   ecx  the number
; @retval  None
;
Remove:
.Remove_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       r12, [First]                                        ; begin with the first address
.Remove_Look:
  mov       rbx, [r12]                                          ; load address of the node
  cmp       rbx, 0                                              ; is this the end?
  je        .Remove_Pop_Registers                               ; yes, the number is not here
  cmp       [rbx+Node.number], ecx                              ; is it the right one?
  je        .Remove_Cut                                         ; yes, take it out
  lea       r12, [rbx+Node.next]                                ; go to the next address
  jmp       .Remove_Look                                        ; look again
.Remove_Cut:
  mov       rax, [rbx+Node.next]                                ; load what comes behind it
  mov       [r12], rax                                          ; the chain goes on there
  mov       rcx, rbx                                            ; load address of the node
  call      free                                                ; give its room back
.Remove_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Builds a chain and takes one number out.
;
; @details The last number that comes in is the first one in the chain.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, 10                                             ; load the number
  call      Add_Front                                           ; put it in front
  mov       ecx, 20                                             ; load the number
  call      Add_Front                                           ; put it in front
  mov       ecx, 30                                             ; load the number
  call      Add_Front                                           ; put it in front
  mov       ecx, 40                                             ; load the number
  call      Add_Front                                           ; put it in front
  call      Show_Chain                                          ; show the chain
  mov       ecx, 20                                             ; load the number
  call      Remove                                              ; take it out
  call      Show_Chain                                          ; show it again
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                      | **What it does**                                             |
| -------- | ----------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                 | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern free`                 | `free` is not in this file. The linker finds it in a library. |
| 15       | `extern malloc`               | `malloc` is not in this file. The linker finds it in a library. |
| 16       | `extern printf`               | `printf` is not in this file. The linker finds it in a library. |
| 17       | `extern putchar`              | `putchar` is not in this file. The linker finds it in a library. |
| 19       | `global main`                 | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 21       | `struc Node`                  | It begins the plan of a thing with several fields, called `Node`. It makes no bytes. NASM only counts the distances of the fields. |
| 22       | `.next:`                      | A name for this place inside the data.                       |
| 23       | `resq 1`                      | It reserves room in memory: 8 bytes. It is 0 when the program starts. |
| 24       | `.number:`                    | A name for this place inside the data.                       |
| 25       | `resd 1`                      | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 26       | `alignb 8`                    | It leaves bytes empty until the address is divisible by 8.   |
| 27       | `endstruc`                    | The plan ends here. NASM now also knows `Node_size`, the number of bytes of one whole thing. |
| 33       | `section .data`               | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 34       | `First:`                      | A name for the memory that follows. In the code, `First` is the address of its first byte, and `[First]` is what lies there. |
| 35       | `dq 0`                        | It writes a number into memory. `dq` means 8 bytes for each number. |
| 36       | `Form:`                       | A name for the memory that follows. In the code, `Form` is the address of its first byte, and `[Form]` is what lies there. |
| 37       | `db "%d ", 0`                 | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 43       | `section .text`               | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 53       | `Add_Front:`                  | The function `Add_Front` begins here. What it does: Puts a number in front of the chain. |
| 54       | `.Add_Front_Push_Registers:`  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Add_Front_Push_Registers`. |
| 55       | `push rbx`                    | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 56       | `sub rsp, 32`                 | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 57       | `mov ebx, ecx`                | It copies the number in `ecx` into `ebx`. `ecx` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 58       | `mov ecx, Node_size`          | It puts the number `Node_size` (the bytes of one whole `Node`) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 59       | `call malloc`                 | It calls the function `malloc`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `malloc`. When `malloc` is done, its `ret` comes back to the next line. What `malloc` does: gives room on the heap. |
| 60       | `mov [rax+Node.number], ebx`  | It copies the number in `ebx` into the memory at the address in `rax` plus the distance of the field `Node.number` (4 bytes). The old number there is gone. No flag changes. |
| 61       | `mov r10, [First]`            | It goes to the memory at the place that is called `First`, reads 8 bytes and copies them into `r10`. The memory keeps its number. The old number in `r10` is gone. No flag changes. |
| 62       | `mov [rax+Node.next], r10`    | It copies the number in `r10` into the memory at the address in `rax` plus the distance of the field `Node.next` (8 bytes). The old number there is gone. No flag changes. |
| 63       | `mov [First], rax`            | It copies the number in `rax` into the memory at the place that is called `First` (8 bytes). The old number there is gone. No flag changes. |
| 64       | `.Add_Front_Pop_Registers:`   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Add_Front_Pop_Registers`. |
| 65       | `add rsp, 32`                 | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 66       | `pop rbx`                     | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 67       | `ret`                         | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 77       | `Show_Chain:`                 | The function `Show_Chain` begins here. What it does: Shows all numbers of the chain. |
| 78       | `.Show_Chain_Push_Registers:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Chain_Push_Registers`. |
| 79       | `push rbx`                    | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 80       | `sub rsp, 32`                 | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 81       | `mov rbx, [First]`            | It goes to the memory at the place that is called `First`, reads 8 bytes and copies them into `rbx`. The memory keeps its number. The old number in `rbx` is gone. No flag changes. |
| 82       | `.Show_Chain_Next:`           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Chain_Next`. |
| 83       | `cmp rbx, 0`                  | It compares the number in `rbx` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 84       | `je .Show_Chain_Done`         | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Show_Chain_Done`. If no, it simply goes on with the next line. |
| 85       | `lea rcx, [Form]`             | It works out the address of `Form` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 86       | `mov edx, [rbx+Node.number]`  | It goes to the memory at the address in `rbx` plus the distance of the field `Node.number`, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 87       | `call printf`                 | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 88       | `mov rbx, [rbx+Node.next]`    | It goes to the memory at the address in `rbx` plus the distance of the field `Node.next`, reads 8 bytes and copies them into `rbx`. The memory keeps its number. The old number in `rbx` is gone. No flag changes. |
| 89       | `jmp .Show_Chain_Next`        | It jumps to `.Show_Chain_Next`, always, without a question. The program goes on there. No flag changes. |
| 90       | `.Show_Chain_Done:`           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Chain_Done`. |
| 91       | `mov ecx, 10`                 | It puts the number 10 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 92       | `call putchar`                | It calls the function `putchar`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `putchar`. When `putchar` is done, its `ret` comes back to the next line. What `putchar` does: writes one letter on the screen. |
| 93       | `.Show_Chain_Pop_Registers:`  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Chain_Pop_Registers`. |
| 94       | `add rsp, 32`                 | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 95       | `pop rbx`                     | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 96       | `ret`                         | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 106      | `Remove:`                     | The function `Remove` begins here. What it does: Takes a number out of the chain. |
| 107      | `.Remove_Push_Registers:`     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Remove_Push_Registers`. |
| 108      | `push rbx`                    | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 109      | `push r12`                    | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 110      | `sub rsp, 40`                 | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 111      | `lea r12, [First]`            | It works out the address of `First` and puts this address into `r12`. It only calculates: it does not read the memory. No flag changes. |
| 112      | `.Remove_Look:`               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Remove_Look`. |
| 113      | `mov rbx, [r12]`              | It goes to the memory at the address in `r12`, reads 8 bytes and copies them into `rbx`. The memory keeps its number. The old number in `rbx` is gone. No flag changes. |
| 114      | `cmp rbx, 0`                  | It compares the number in `rbx` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 115      | `je .Remove_Pop_Registers`    | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Remove_Pop_Registers`. If no, it simply goes on with the next line. |
| 116      | `cmp [rbx+Node.number], ecx`  | It compares the number in memory at the address in `rbx` plus the distance of the field `Node.number` (4 bytes) with the number in `ecx`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 117      | `je .Remove_Cut`              | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Remove_Cut`. If no, it simply goes on with the next line. |
| 118      | `lea r12, [rbx+Node.next]`    | It works out the address in `rbx` plus the distance of the field `Node.next` and puts this address into `r12`. It only calculates: it does not read the memory. No flag changes. |
| 119      | `jmp .Remove_Look`            | It jumps to `.Remove_Look`, always, without a question. The program goes on there. No flag changes. |
| 120      | `.Remove_Cut:`                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Remove_Cut`. |
| 121      | `mov rax, [rbx+Node.next]`    | It goes to the memory at the address in `rbx` plus the distance of the field `Node.next`, reads 8 bytes and copies them into `rax`. The memory keeps its number. The old number in `rax` is gone. No flag changes. |
| 122      | `mov [r12], rax`              | It copies the number in `rax` into the memory at the address in `r12` (8 bytes). The old number there is gone. No flag changes. |
| 123      | `mov rcx, rbx`                | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 124      | `call free`                   | It calls the function `free`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `free`. When `free` is done, its `ret` comes back to the next line. What `free` does: gives room back to the heap. |
| 125      | `.Remove_Pop_Registers:`      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Remove_Pop_Registers`. |
| 126      | `add rsp, 40`                 | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 127      | `pop r12`                     | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 128      | `pop rbx`                     | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 129      | `ret`                         | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 139      | `main:`                       | The function `main` begins here. What it does: Builds a chain and takes one number out. |
| 140      | `.main_Push_Registers:`       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 141      | `sub rsp, 40`                 | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 142      | `mov ecx, 10`                 | It puts the number 10 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 143      | `call Add_Front`              | It calls the function `Add_Front`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Front`. When `Add_Front` is done, its `ret` comes back to the next line. What `Add_Front` does: Puts a number in front of the chain. |
| 144      | `mov ecx, 20`                 | It puts the number 20 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 145      | `call Add_Front`              | It calls the function `Add_Front`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Front`. When `Add_Front` is done, its `ret` comes back to the next line. What `Add_Front` does: Puts a number in front of the chain. |
| 146      | `mov ecx, 30`                 | It puts the number 30 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 147      | `call Add_Front`              | It calls the function `Add_Front`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Front`. When `Add_Front` is done, its `ret` comes back to the next line. What `Add_Front` does: Puts a number in front of the chain. |
| 148      | `mov ecx, 40`                 | It puts the number 40 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 149      | `call Add_Front`              | It calls the function `Add_Front`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Front`. When `Add_Front` is done, its `ret` comes back to the next line. What `Add_Front` does: Puts a number in front of the chain. |
| 150      | `call Show_Chain`             | It calls the function `Show_Chain`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Chain`. When `Show_Chain` is done, its `ret` comes back to the next line. What `Show_Chain` does: Shows all numbers of the chain. |
| 151      | `mov ecx, 20`                 | It puts the number 20 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 152      | `call Remove`                 | It calls the function `Remove`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Remove`. When `Remove` is done, its `ret` comes back to the next line. What `Remove` does: Takes a number out of the chain. |
| 153      | `call Show_Chain`             | It calls the function `Show_Chain`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Chain`. When `Show_Chain` is done, its `ret` comes back to the next line. What `Show_Chain` does: Shows all numbers of the chain. |
| 154      | `.main_Pop_Registers:`        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 155      | `xor eax, eax`                | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 156      | `add rsp, 40`                 | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 157      | `ret`                         | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `chain` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK055
PS> nasm -f win64 chain.asm
PS> gcc chain.obj -o chain.exe
PS> gdb -q .\chain.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7176314ea in main ()
(gdb) x/i $rip
=> 0x7ff7176314ea <main>:    sub    rsp,0x28
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 55 chain
```

#### Step 1 of 164, line 141: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7176314ea <main>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff717637170     140699226042736        r8  0x7471f0           7631344              * rip    0x7ff7176314ee     <main+4>
  rbx 0x7ff717637040     140699226042432        r9  0x743718           7616280                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x2acc3f43bcbf     47056723098815         cs     0x33               51
  rdx 0x73def0           7593712                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff717637040
0x5ffe80:    0x0000000000000001    0x00007ff7176310c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 40 = 6291040 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe60`. `rip` was `0x7ff7176314ea` and is now `0x7ff7176314ee`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 164, line 142: `mov ecx, 10`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff7176314ee <main+4>:    mov    ecx,0xa
(gdb) stepi
(gdb) info registers
  rax 0x7ff717637170     140699226042736        r8  0x7471f0           7631344              * rip    0x7ff7176314f3     <main+9>
  rbx 0x7ff717637040     140699226042432        r9  0x743718           7616280                eflags 0x206              [ PF IF ]
* rcx 0xa                10                     r10 0x2acc3f43bcbf     47056723098815         cs     0x33               51
  rdx 0x73def0           7593712                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff717637040
0x5ffe80:    0x0000000000000001    0x00007ff7176310c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It puts the number 10 (in hex `0xa`) into `ecx`. That fills 4 bytes. Before, `ecx` held `1`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0xa`. `rip` was `0x7ff7176314ee` and is now `0x7ff7176314f3`. The instruction is 5 bytes long (`b9 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 164, line 143: `call Add_Front`

*put it in front*

```text
(gdb) x/i $rip
=> 0x7ff7176314f3 <main+9>:    call   0x7ff717631450 <Add_Front.Add_Front_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff717637170     140699226042736        r8  0x7471f0           7631344              * rip    0x7ff717631450     <Add_Front.Add_Fron…
  rbx 0x7ff717637040     140699226042432        r9  0x743718           7616280                eflags 0x206              [ PF IF ]
  rcx 0xa                10                     r10 0x2acc3f43bcbf     47056723098815         cs     0x33               51
  rdx 0x73def0           7593712                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7176314f8    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff717637040    0x0000000000000001
0x5ffe88:    0x00007ff7176310c9    0x00007ff700000002
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7176314f8`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Add_Front`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff7176314f3` and is now `0x7ff717631450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `f8 14 63 17 f7 7f 00 00`. As a number that is `0x7ff7176314f8`.

#### Step 4 of 164, line 55: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff717631450 <Add_Front.Add_Front_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff717637170     140699226042736        r8  0x7471f0           7631344              * rip    0x7ff717631451     <Add_Front.Add_Fron…
  rbx 0x7ff717637040     140699226042432        r9  0x743718           7616280                eflags 0x206              [ PF IF ]
  rcx 0xa                10                     r10 0x2acc3f43bcbf     47056723098815         cs     0x33               51
  rdx 0x73def0           7593712                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff717637040    0x00007ff7176314f8
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff717637040
0x5ffe80:    0x0000000000000001    0x00007ff7176310c9
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe58` becomes `0x5ffe50`. Then the number `0x7ff717637040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe50`. `rip` was `0x7ff717631450` and is now `0x7ff717631451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe50`, holds `40 70 63 17 f7 7f 00 00`. As a number that is `0x7ff717637040`.

#### Step 5 of 164, line 56: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff717631451 <Add_Front.Add_Front_Push_Registers+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff717637170     140699226042736        r8  0x7471f0           7631344              * rip    0x7ff717631455     <Add_Front.Add_Fron…
  rbx 0x7ff717637040     140699226042432        r9  0x743718           7616280                eflags 0x206              [ PF IF ]
  rcx 0xa                10                     r10 0x2acc3f43bcbf     47056723098815         cs     0x33               51
  rdx 0x73def0           7593712                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff717637040    0x00007ff7176314f8
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 − 32 = 6290992 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe30`. `rip` was `0x7ff717631451` and is now `0x7ff717631455`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 6 of 164, line 57: `mov ebx, ecx`

*keep the number*

```text
(gdb) x/i $rip
=> 0x7ff717631455 <Add_Front.Add_Front_Push_Registers+5>:    mov    ebx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff717637170     140699226042736        r8  0x7471f0           7631344              * rip    0x7ff717631457     <Add_Front.Add_Fron…
* rbx 0xa                10                     r9  0x743718           7616280                eflags 0x206              [ PF IF ]
  rcx 0xa                10                     r10 0x2acc3f43bcbf     47056723098815         cs     0x33               51
  rdx 0x73def0           7593712                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff717637040    0x00007ff7176314f8
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It copies 4 bytes from `ecx` into `ebx`. The number is 10 (in hex `0xa`). Before, `ebx` held `0x17637040`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff717637040` and is now `0xa`. `rip` was `0x7ff717631455` and is now `0x7ff717631457`. The instruction is 2 bytes long (`89 cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 164, line 58: `mov ecx, Node_size`

*load the size of one node*

```text
(gdb) x/i $rip
=> 0x7ff717631457 <Add_Front.Add_Front_Push_Registers+7>:    mov    ecx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x7ff717637170     140699226042736        r8  0x7471f0           7631344              * rip    0x7ff71763145c     <Add_Front.Add_Fron…
  rbx 0xa                10                     r9  0x743718           7616280                eflags 0x206              [ PF IF ]
* rcx 0x10               16                     r10 0x2acc3f43bcbf     47056723098815         cs     0x33               51
  rdx 0x73def0           7593712                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff717637040    0x00007ff7176314f8
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It puts the number 16 (in hex `0x10`) into `ecx`. That fills 4 bytes. Before, `ecx` held 10 (in hex `0xa`). That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0xa` and is now `0x10`. `rip` was `0x7ff717631457` and is now `0x7ff71763145c`. The instruction is 5 bytes long (`b9 10 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 164, line 59: `call malloc`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x7ff71763145c <Add_Front.Add_Front_Push_Registers+12>:    call   0x7ff7176328d8 <malloc>
(gdb) nexti
(gdb) info registers
* rax 0x73df30           7593776              * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631461     <Add_Front.Add_Fron…
  rbx 0xa                10                   * r9  0x730070           7536752                eflags 0x206              [ PF IF ]
* rcx 0x730000           7536640              * r10 0x1                1                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x000000000000000a    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff717637040    0x00007ff7176314f8
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `malloc`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 7593776 (in hex `0x73df30`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff717637170` and is now `0x73df30`. `rcx` was `0x10` and is now `0x730000`. `rdx` was `0x73def0` and is now `0x10000`. `r8` was `0x7471f0` and is now `0x7ffffffffffffffc`. `r9` was `0x743718` and is now `0x730070`. `r10` was `0x2acc3f43bcbf` and is now `0x1`. `r11` was `0x5ffe88` and is now `0x1`. `rip` was `0x7ff71763145c` and is now `0x7ff717631461`. The instruction is 5 bytes long (`e8 77 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 164, line 60: `mov [rax+Node.number], ebx`

*store the number*

```text
(gdb) x/i $rip
=> 0x7ff717631461 <Add_Front.Add_Front_Push_Registers+17>:    mov    DWORD PTR [rax+0x8],ebx
(gdb) x/4xb 0x73df38
0x73df38:    0x0d    0xf0    0xad    0xba
(gdb) stepi
(gdb) info registers
  rax 0x73df30           7593776                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631464     <Add_Front.Add_Fron…
  rbx 0xa                10                     r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x000000000000000a    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff717637040    0x00007ff7176314f8
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/4xb 0x73df38
0x73df38:    0x0a    0x00    0x00    0x00
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds 7593776 (in hex `0x73df30`). It calculates `rax+0x8` and gets `0x73df38`. It copies 4 bytes from `ebx` into the memory at `[rax+Node.number]`. The number is 10 (in hex `0xa`). Before, the memory at `[rax+Node.number]` held `0xbaadf00d`. That old number is gone now. `ebx` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff717631461` and is now `0x7ff717631464`. The instruction is 3 bytes long (`89 58 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x73df38` were `0d f0 ad ba` and are now `0a 00 00 00`. The lowest byte stands first. As a number that is 10 (in hex `0xa`).

#### Step 10 of 164, line 61: `mov r10, [First]`

*load address of the old first one*

```text
(gdb) x/i $rip
=> 0x7ff717631464 <Add_Front.Add_Front_Push_Registers+20>:    mov    r10,QWORD PTR [rip+0x1b95]        # 0x7ff717633000 <__data_start__>
(gdb) x/8xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x73df30           7593776                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763146b     <Add_Front.Add_Fron…
  rbx 0xa                10                     r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640              * r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x000000000000000a    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff717637040    0x00007ff7176314f8
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/8xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff717633000`. That is the place that we call `First`. It copies 8 bytes from the memory at `[First]` into `r10`. The number is `0`. Before, `r10` held `1`. That old number is gone now. The memory at `[First]` still holds its number, because `mov` only copies.
- **Registers:**  `r10` was `0x1` and is now `0x0`. `rip` was `0x7ff717631464` and is now `0x7ff71763146b`. The instruction is 7 bytes long (`4c 8b 15 95 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff717633000` (`First`): `00 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 11 of 164, line 62: `mov [rax+Node.next], r10`

*it comes behind the new one*

```text
(gdb) x/i $rip
=> 0x7ff71763146b <Add_Front.Add_Front_Push_Registers+27>:    mov    QWORD PTR [rax],r10
(gdb) x/8xb 0x73df30
0x73df30:    0x0d    0xf0    0xad    0xba    0x0d    0xf0    0xad    0xba
(gdb) stepi
(gdb) info registers
  rax 0x73df30           7593776                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763146e     <Add_Front.Add_Fron…
  rbx 0xa                10                     r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640                r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x000000000000000a    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff717637040    0x00007ff7176314f8
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/8xb 0x73df30
0x73df30:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds 7593776 (in hex `0x73df30`). That is the address: `0x73df30`. It copies 8 bytes from `r10` into the memory at `[rax+Node.next]`. The number is `0`. Before, the memory at `[rax+Node.next]` held `0xbaadf00dbaadf00d`. That old number is gone now. `r10` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff71763146b` and is now `0x7ff71763146e`. The instruction is 3 bytes long (`4c 89 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x73df30` were `0d f0 ad ba 0d f0 ad ba` and are now `00 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `0`.

#### Step 12 of 164, line 63: `mov [First], rax`

*the new one is the first now*

```text
(gdb) x/i $rip
=> 0x7ff71763146e <Add_Front.Add_Front_Push_Registers+30>:    mov    QWORD PTR [rip+0x1b8b],rax        # 0x7ff717633000 <__data_start__>
(gdb) x/8xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x73df30           7593776                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631475     <Add_Front.Add_Fron…
  rbx 0xa                10                     r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640                r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x000000000000000a    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff717637040    0x00007ff7176314f8
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/8xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x30    0xdf    0x73    0x00    0x00    0x00    0x00    0x00
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x30    0xdf    0x73    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff717633000`. That is the place that we call `First`. It copies 8 bytes from `rax` into the memory at `[First]`. The number is 7593776 (in hex `0x73df30`). Before, the memory at `[First]` held `0`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff71763146e` and is now `0x7ff717631475`. The instruction is 7 bytes long (`48 89 05 8b 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff717633000` (`First`) were `00 00 00 00 00 00 00 00` and are now `30 df 73 00 00 00 00 00`. The lowest byte stands first. As a number that is 7593776 (in hex `0x73df30`).

#### Step 13 of 164, line 65: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff717631475 <Add_Front.Add_Front_Pop_Registers>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x73df30           7593776                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631479     <Add_Front.Add_Fron…
  rbx 0xa                10                     r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640                r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff717637040    0x00007ff7176314f8
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff717637040
0x5ffe80:    0x0000000000000001    0x00007ff7176310c9
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x30    0xdf    0x73    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `rsp` held 6290992 (in hex `0x5ffe30`). The processor calculates 6290992 + 32 = 6291024 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe30` and is now `0x5ffe50`. `rip` was `0x7ff717631475` and is now `0x7ff717631479`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 14 of 164, line 66: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff717631479 <Add_Front.Add_Front_Pop_Registers+4>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x73df30           7593776                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763147a     <Add_Front.Add_Fron…
* rbx 0x7ff717637040     140699226042432        r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640                r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7176314f8    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff717637040    0x0000000000000001
0x5ffe88:    0x00007ff7176310c9    0x00007ff700000002
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x30    0xdf    0x73    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff717637040`. Then `rsp` becomes 8 larger: `0x5ffe50` becomes `0x5ffe58`.
- **Registers:**  `rbx` was `0xa` and is now `0x7ff717637040`. `rsp` was `0x5ffe50` and is now `0x5ffe58`. `rip` was `0x7ff717631479` and is now `0x7ff71763147a`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe50`. There stood `40 70 63 17 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 15 of 164, line 67: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff71763147a <Add_Front.Add_Front_Pop_Registers+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x73df30           7593776                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7176314f8     <main+14>
  rbx 0x7ff717637040     140699226042432        r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640                r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff717637040
0x5ffe80:    0x0000000000000001    0x00007ff7176310c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x30    0xdf    0x73    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7176314f8`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff71763147a` and is now `0x7ff7176314f8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `f8 14 63 17 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 16 of 164, line 144: `mov ecx, 20`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff7176314f8 <main+14>:    mov    ecx,0x14
(gdb) stepi
(gdb) info registers
  rax 0x73df30           7593776                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7176314fd     <main+19>
  rbx 0x7ff717637040     140699226042432        r9  0x730070           7536752                eflags 0x206              [ PF IF ]
* rcx 0x14               20                     r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff717637040
0x5ffe80:    0x0000000000000001    0x00007ff7176310c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x30    0xdf    0x73    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It puts the number 20 (in hex `0x14`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x730000`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x730000` and is now `0x14`. `rip` was `0x7ff7176314f8` and is now `0x7ff7176314fd`. The instruction is 5 bytes long (`b9 14 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 164, line 145: `call Add_Front`

*put it in front*

```text
(gdb) x/i $rip
=> 0x7ff7176314fd <main+19>:    call   0x7ff717631450 <Add_Front.Add_Front_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x73df30           7593776                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631450     <Add_Front.Add_Fron…
  rbx 0x7ff717637040     140699226042432        r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x14               20                     r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff717631502    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff717637040    0x0000000000000001
0x5ffe88:    0x00007ff7176310c9    0x00007ff700000002
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x30    0xdf    0x73    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff717631502`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Add_Front`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff7176314fd` and is now `0x7ff717631450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `02 15 63 17 f7 7f 00 00`. As a number that is `0x7ff717631502`.

#### Step 18 of 164, line 55: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff717631450 <Add_Front.Add_Front_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x73df30           7593776                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631451     <Add_Front.Add_Fron…
  rbx 0x7ff717637040     140699226042432        r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x14               20                     r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff717637040    0x00007ff717631502
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff717637040
0x5ffe80:    0x0000000000000001    0x00007ff7176310c9
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x30    0xdf    0x73    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe58` becomes `0x5ffe50`. Then the number `0x7ff717637040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe50`. `rip` was `0x7ff717631450` and is now `0x7ff717631451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe50`, holds `40 70 63 17 f7 7f 00 00`. As a number that is `0x7ff717637040`.

#### Step 19 of 164, line 56: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff717631451 <Add_Front.Add_Front_Push_Registers+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x73df30           7593776                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631455     <Add_Front.Add_Fron…
  rbx 0x7ff717637040     140699226042432        r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x14               20                     r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x000000000000000a    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff717637040    0x00007ff717631502
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x30    0xdf    0x73    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 − 32 = 6290992 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe30`. `rip` was `0x7ff717631451` and is now `0x7ff717631455`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 20 of 164, line 57: `mov ebx, ecx`

*keep the number*

```text
(gdb) x/i $rip
=> 0x7ff717631455 <Add_Front.Add_Front_Push_Registers+5>:    mov    ebx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x73df30           7593776                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631457     <Add_Front.Add_Fron…
* rbx 0x14               20                     r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x14               20                     r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x000000000000000a    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff717637040    0x00007ff717631502
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x30    0xdf    0x73    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It copies 4 bytes from `ecx` into `ebx`. The number is 20 (in hex `0x14`). Before, `ebx` held `0x17637040`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff717637040` and is now `0x14`. `rip` was `0x7ff717631455` and is now `0x7ff717631457`. The instruction is 2 bytes long (`89 cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 164, line 58: `mov ecx, Node_size`

*load the size of one node*

```text
(gdb) x/i $rip
=> 0x7ff717631457 <Add_Front.Add_Front_Push_Registers+7>:    mov    ecx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x73df30           7593776                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763145c     <Add_Front.Add_Fron…
  rbx 0x14               20                     r9  0x730070           7536752                eflags 0x206              [ PF IF ]
* rcx 0x10               16                     r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x000000000000000a    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff717637040    0x00007ff717631502
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x30    0xdf    0x73    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It puts the number 16 (in hex `0x10`) into `ecx`. That fills 4 bytes. Before, `ecx` held 20 (in hex `0x14`). That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x14` and is now `0x10`. `rip` was `0x7ff717631457` and is now `0x7ff71763145c`. The instruction is 5 bytes long (`b9 10 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 164, line 59: `call malloc`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x7ff71763145c <Add_Front.Add_Front_Push_Registers+12>:    call   0x7ff7176328d8 <malloc>
(gdb) nexti
(gdb) info registers
* rax 0x743840           7616576                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631461     <Add_Front.Add_Fron…
  rbx 0x14               20                     r9  0x730070           7536752                eflags 0x206              [ PF IF ]
* rcx 0x730000           7536640              * r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000014    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff717637040    0x00007ff717631502
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x30    0xdf    0x73    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `malloc`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 7616576 (in hex `0x743840`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x73df30` and is now `0x743840`. `rcx` was `0x10` and is now `0x730000`. `r10` was `0x0` and is now `0x1`. `rip` was `0x7ff71763145c` and is now `0x7ff717631461`. The instruction is 5 bytes long (`e8 77 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 23 of 164, line 60: `mov [rax+Node.number], ebx`

*store the number*

```text
(gdb) x/i $rip
=> 0x7ff717631461 <Add_Front.Add_Front_Push_Registers+17>:    mov    DWORD PTR [rax+0x8],ebx
(gdb) x/4xb 0x743848
0x743848:    0x0d    0xf0    0xad    0xba
(gdb) stepi
(gdb) info registers
  rax 0x743840           7616576                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631464     <Add_Front.Add_Fron…
  rbx 0x14               20                     r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000014    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff717637040    0x00007ff717631502
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/4xb 0x743848
0x743848:    0x14    0x00    0x00    0x00
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x30    0xdf    0x73    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds 7616576 (in hex `0x743840`). It calculates `rax+0x8` and gets `0x743848`. It copies 4 bytes from `ebx` into the memory at `[rax+Node.number]`. The number is 20 (in hex `0x14`). Before, the memory at `[rax+Node.number]` held `0xbaadf00d`. That old number is gone now. `ebx` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff717631461` and is now `0x7ff717631464`. The instruction is 3 bytes long (`89 58 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x743848` were `0d f0 ad ba` and are now `14 00 00 00`. The lowest byte stands first. As a number that is 20 (in hex `0x14`).

#### Step 24 of 164, line 61: `mov r10, [First]`

*load address of the old first one*

```text
(gdb) x/i $rip
=> 0x7ff717631464 <Add_Front.Add_Front_Push_Registers+20>:    mov    r10,QWORD PTR [rip+0x1b95]        # 0x7ff717633000 <__data_start__>
(gdb) x/8xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x30    0xdf    0x73    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x743840           7616576                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763146b     <Add_Front.Add_Fron…
  rbx 0x14               20                     r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640              * r10 0x73df30           7593776                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000014    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff717637040    0x00007ff717631502
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/8xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x30    0xdf    0x73    0x00    0x00    0x00    0x00    0x00
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x30    0xdf    0x73    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff717633000`. That is the place that we call `First`. It copies 8 bytes from the memory at `[First]` into `r10`. The number is 7593776 (in hex `0x73df30`). Before, `r10` held `1`. That old number is gone now. The memory at `[First]` still holds its number, because `mov` only copies.
- **Registers:**  `r10` was `0x1` and is now `0x73df30`. `rip` was `0x7ff717631464` and is now `0x7ff71763146b`. The instruction is 7 bytes long (`4c 8b 15 95 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff717633000` (`First`): `30 df 73 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 7593776 (in hex `0x73df30`).

#### Step 25 of 164, line 62: `mov [rax+Node.next], r10`

*it comes behind the new one*

```text
(gdb) x/i $rip
=> 0x7ff71763146b <Add_Front.Add_Front_Push_Registers+27>:    mov    QWORD PTR [rax],r10
(gdb) x/8xb 0x743840
0x743840:    0x0d    0xf0    0xad    0xba    0x0d    0xf0    0xad    0xba
(gdb) stepi
(gdb) info registers
  rax 0x743840           7616576                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763146e     <Add_Front.Add_Fron…
  rbx 0x14               20                     r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640                r10 0x73df30           7593776                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000014    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff717637040    0x00007ff717631502
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/8xb 0x743840
0x743840:    0x30    0xdf    0x73    0x00    0x00    0x00    0x00    0x00
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x30    0xdf    0x73    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds 7616576 (in hex `0x743840`). That is the address: `0x743840`. It copies 8 bytes from `r10` into the memory at `[rax+Node.next]`. The number is 7593776 (in hex `0x73df30`). Before, the memory at `[rax+Node.next]` held `0xbaadf00dbaadf00d`. That old number is gone now. `r10` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff71763146b` and is now `0x7ff71763146e`. The instruction is 3 bytes long (`4c 89 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x743840` were `0d f0 ad ba 0d f0 ad ba` and are now `30 df 73 00 00 00 00 00`. The lowest byte stands first. As a number that is 7593776 (in hex `0x73df30`).

#### Step 26 of 164, line 63: `mov [First], rax`

*the new one is the first now*

```text
(gdb) x/i $rip
=> 0x7ff71763146e <Add_Front.Add_Front_Push_Registers+30>:    mov    QWORD PTR [rip+0x1b8b],rax        # 0x7ff717633000 <__data_start__>
(gdb) x/8xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x30    0xdf    0x73    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x743840           7616576                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631475     <Add_Front.Add_Fron…
  rbx 0x14               20                     r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640                r10 0x73df30           7593776                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000014    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff717637040    0x00007ff717631502
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/8xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x40    0x38    0x74    0x00    0x00    0x00    0x00    0x00
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x40    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff717633000`. That is the place that we call `First`. It copies 8 bytes from `rax` into the memory at `[First]`. The number is 7616576 (in hex `0x743840`). Before, the memory at `[First]` held `0x73df30`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff71763146e` and is now `0x7ff717631475`. The instruction is 7 bytes long (`48 89 05 8b 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff717633000` (`First`) were `30 df 73 00 00 00 00 00` and are now `40 38 74 00 00 00 00 00`. The lowest byte stands first. As a number that is 7616576 (in hex `0x743840`).

#### Step 27 of 164, line 65: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff717631475 <Add_Front.Add_Front_Pop_Registers>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x743840           7616576                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631479     <Add_Front.Add_Fron…
  rbx 0x14               20                     r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640                r10 0x73df30           7593776                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff717637040    0x00007ff717631502
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff717637040
0x5ffe80:    0x0000000000000001    0x00007ff7176310c9
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x40    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `rsp` held 6290992 (in hex `0x5ffe30`). The processor calculates 6290992 + 32 = 6291024 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe30` and is now `0x5ffe50`. `rip` was `0x7ff717631475` and is now `0x7ff717631479`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 28 of 164, line 66: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff717631479 <Add_Front.Add_Front_Pop_Registers+4>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x743840           7616576                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763147a     <Add_Front.Add_Fron…
* rbx 0x7ff717637040     140699226042432        r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640                r10 0x73df30           7593776                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff717631502    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff717637040    0x0000000000000001
0x5ffe88:    0x00007ff7176310c9    0x00007ff700000002
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x40    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff717637040`. Then `rsp` becomes 8 larger: `0x5ffe50` becomes `0x5ffe58`.
- **Registers:**  `rbx` was `0x14` and is now `0x7ff717637040`. `rsp` was `0x5ffe50` and is now `0x5ffe58`. `rip` was `0x7ff717631479` and is now `0x7ff71763147a`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe50`. There stood `40 70 63 17 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 29 of 164, line 67: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff71763147a <Add_Front.Add_Front_Pop_Registers+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x743840           7616576                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631502     <main+24>
  rbx 0x7ff717637040     140699226042432        r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640                r10 0x73df30           7593776                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff717637040
0x5ffe80:    0x0000000000000001    0x00007ff7176310c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x40    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff717631502`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff71763147a` and is now `0x7ff717631502`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `02 15 63 17 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 30 of 164, line 146: `mov ecx, 30`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff717631502 <main+24>:    mov    ecx,0x1e
(gdb) stepi
(gdb) info registers
  rax 0x743840           7616576                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631507     <main+29>
  rbx 0x7ff717637040     140699226042432        r9  0x730070           7536752                eflags 0x206              [ PF IF ]
* rcx 0x1e               30                     r10 0x73df30           7593776                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff717637040
0x5ffe80:    0x0000000000000001    0x00007ff7176310c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x40    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It puts the number 30 (in hex `0x1e`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x730000`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x730000` and is now `0x1e`. `rip` was `0x7ff717631502` and is now `0x7ff717631507`. The instruction is 5 bytes long (`b9 1e 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 164, line 147: `call Add_Front`

*put it in front*

```text
(gdb) x/i $rip
=> 0x7ff717631507 <main+29>:    call   0x7ff717631450 <Add_Front.Add_Front_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x743840           7616576                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631450     <Add_Front.Add_Fron…
  rbx 0x7ff717637040     140699226042432        r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x1e               30                     r10 0x73df30           7593776                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71763150c    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff717637040    0x0000000000000001
0x5ffe88:    0x00007ff7176310c9    0x00007ff700000002
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x40    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff71763150c`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Add_Front`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff717631507` and is now `0x7ff717631450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `0c 15 63 17 f7 7f 00 00`. As a number that is `0x7ff71763150c`.

#### Step 32 of 164, line 55: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff717631450 <Add_Front.Add_Front_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x743840           7616576                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631451     <Add_Front.Add_Fron…
  rbx 0x7ff717637040     140699226042432        r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x1e               30                     r10 0x73df30           7593776                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff717637040    0x00007ff71763150c
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff717637040
0x5ffe80:    0x0000000000000001    0x00007ff7176310c9
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x40    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe58` becomes `0x5ffe50`. Then the number `0x7ff717637040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe50`. `rip` was `0x7ff717631450` and is now `0x7ff717631451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe50`, holds `40 70 63 17 f7 7f 00 00`. As a number that is `0x7ff717637040`.

#### Step 33 of 164, line 56: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff717631451 <Add_Front.Add_Front_Push_Registers+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x743840           7616576                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631455     <Add_Front.Add_Fron…
  rbx 0x7ff717637040     140699226042432        r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x1e               30                     r10 0x73df30           7593776                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000014    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff717637040    0x00007ff71763150c
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x40    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 − 32 = 6290992 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe30`. `rip` was `0x7ff717631451` and is now `0x7ff717631455`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 34 of 164, line 57: `mov ebx, ecx`

*keep the number*

```text
(gdb) x/i $rip
=> 0x7ff717631455 <Add_Front.Add_Front_Push_Registers+5>:    mov    ebx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x743840           7616576                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631457     <Add_Front.Add_Fron…
* rbx 0x1e               30                     r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x1e               30                     r10 0x73df30           7593776                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000014    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff717637040    0x00007ff71763150c
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x40    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It copies 4 bytes from `ecx` into `ebx`. The number is 30 (in hex `0x1e`). Before, `ebx` held `0x17637040`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff717637040` and is now `0x1e`. `rip` was `0x7ff717631455` and is now `0x7ff717631457`. The instruction is 2 bytes long (`89 cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 164, line 58: `mov ecx, Node_size`

*load the size of one node*

```text
(gdb) x/i $rip
=> 0x7ff717631457 <Add_Front.Add_Front_Push_Registers+7>:    mov    ecx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x743840           7616576                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763145c     <Add_Front.Add_Fron…
  rbx 0x1e               30                     r9  0x730070           7536752                eflags 0x206              [ PF IF ]
* rcx 0x10               16                     r10 0x73df30           7593776                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000014    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff717637040    0x00007ff71763150c
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x40    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It puts the number 16 (in hex `0x10`) into `ecx`. That fills 4 bytes. Before, `ecx` held 30 (in hex `0x1e`). That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1e` and is now `0x10`. `rip` was `0x7ff717631457` and is now `0x7ff71763145c`. The instruction is 5 bytes long (`b9 10 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 164, line 59: `call malloc`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x7ff71763145c <Add_Front.Add_Front_Push_Registers+12>:    call   0x7ff7176328d8 <malloc>
(gdb) nexti
(gdb) info registers
* rax 0x743880           7616640                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631461     <Add_Front.Add_Fron…
  rbx 0x1e               30                     r9  0x730070           7536752                eflags 0x206              [ PF IF ]
* rcx 0x730000           7536640              * r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x000000000000001e    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff717637040    0x00007ff71763150c
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x40    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `malloc`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 7616640 (in hex `0x743880`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x743840` and is now `0x743880`. `rcx` was `0x10` and is now `0x730000`. `r10` was `0x73df30` and is now `0x1`. `rip` was `0x7ff71763145c` and is now `0x7ff717631461`. The instruction is 5 bytes long (`e8 77 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 37 of 164, line 60: `mov [rax+Node.number], ebx`

*store the number*

```text
(gdb) x/i $rip
=> 0x7ff717631461 <Add_Front.Add_Front_Push_Registers+17>:    mov    DWORD PTR [rax+0x8],ebx
(gdb) x/4xb 0x743888
0x743888:    0x0d    0xf0    0xad    0xba
(gdb) stepi
(gdb) info registers
  rax 0x743880           7616640                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631464     <Add_Front.Add_Fron…
  rbx 0x1e               30                     r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x000000000000001e    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff717637040    0x00007ff71763150c
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/4xb 0x743888
0x743888:    0x1e    0x00    0x00    0x00
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x40    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds 7616640 (in hex `0x743880`). It calculates `rax+0x8` and gets `0x743888`. It copies 4 bytes from `ebx` into the memory at `[rax+Node.number]`. The number is 30 (in hex `0x1e`). Before, the memory at `[rax+Node.number]` held `0xbaadf00d`. That old number is gone now. `ebx` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff717631461` and is now `0x7ff717631464`. The instruction is 3 bytes long (`89 58 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x743888` were `0d f0 ad ba` and are now `1e 00 00 00`. The lowest byte stands first. As a number that is 30 (in hex `0x1e`).

#### Step 38 of 164, line 61: `mov r10, [First]`

*load address of the old first one*

```text
(gdb) x/i $rip
=> 0x7ff717631464 <Add_Front.Add_Front_Push_Registers+20>:    mov    r10,QWORD PTR [rip+0x1b95]        # 0x7ff717633000 <__data_start__>
(gdb) x/8xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x40    0x38    0x74    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x743880           7616640                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763146b     <Add_Front.Add_Fron…
  rbx 0x1e               30                     r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640              * r10 0x743840           7616576                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x000000000000001e    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff717637040    0x00007ff71763150c
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/8xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x40    0x38    0x74    0x00    0x00    0x00    0x00    0x00
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x40    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff717633000`. That is the place that we call `First`. It copies 8 bytes from the memory at `[First]` into `r10`. The number is 7616576 (in hex `0x743840`). Before, `r10` held `1`. That old number is gone now. The memory at `[First]` still holds its number, because `mov` only copies.
- **Registers:**  `r10` was `0x1` and is now `0x743840`. `rip` was `0x7ff717631464` and is now `0x7ff71763146b`. The instruction is 7 bytes long (`4c 8b 15 95 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff717633000` (`First`): `40 38 74 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 7616576 (in hex `0x743840`).

#### Step 39 of 164, line 62: `mov [rax+Node.next], r10`

*it comes behind the new one*

```text
(gdb) x/i $rip
=> 0x7ff71763146b <Add_Front.Add_Front_Push_Registers+27>:    mov    QWORD PTR [rax],r10
(gdb) x/8xb 0x743880
0x743880:    0x0d    0xf0    0xad    0xba    0x0d    0xf0    0xad    0xba
(gdb) stepi
(gdb) info registers
  rax 0x743880           7616640                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763146e     <Add_Front.Add_Fron…
  rbx 0x1e               30                     r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640                r10 0x743840           7616576                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x000000000000001e    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff717637040    0x00007ff71763150c
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/8xb 0x743880
0x743880:    0x40    0x38    0x74    0x00    0x00    0x00    0x00    0x00
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x40    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds 7616640 (in hex `0x743880`). That is the address: `0x743880`. It copies 8 bytes from `r10` into the memory at `[rax+Node.next]`. The number is 7616576 (in hex `0x743840`). Before, the memory at `[rax+Node.next]` held `0xbaadf00dbaadf00d`. That old number is gone now. `r10` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff71763146b` and is now `0x7ff71763146e`. The instruction is 3 bytes long (`4c 89 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x743880` were `0d f0 ad ba 0d f0 ad ba` and are now `40 38 74 00 00 00 00 00`. The lowest byte stands first. As a number that is 7616576 (in hex `0x743840`).

#### Step 40 of 164, line 63: `mov [First], rax`

*the new one is the first now*

```text
(gdb) x/i $rip
=> 0x7ff71763146e <Add_Front.Add_Front_Push_Registers+30>:    mov    QWORD PTR [rip+0x1b8b],rax        # 0x7ff717633000 <__data_start__>
(gdb) x/8xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x40    0x38    0x74    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x743880           7616640                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631475     <Add_Front.Add_Fron…
  rbx 0x1e               30                     r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640                r10 0x743840           7616576                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x000000000000001e    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff717637040    0x00007ff71763150c
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/8xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x80    0x38    0x74    0x00    0x00    0x00    0x00    0x00
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x80    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff717633000`. That is the place that we call `First`. It copies 8 bytes from `rax` into the memory at `[First]`. The number is 7616640 (in hex `0x743880`). Before, the memory at `[First]` held `0x743840`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff71763146e` and is now `0x7ff717631475`. The instruction is 7 bytes long (`48 89 05 8b 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff717633000` (`First`) were `40 38 74 00 00 00 00 00` and are now `80 38 74 00 00 00 00 00`. The lowest byte stands first. As a number that is 7616640 (in hex `0x743880`).

#### Step 41 of 164, line 65: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff717631475 <Add_Front.Add_Front_Pop_Registers>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x743880           7616640                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631479     <Add_Front.Add_Fron…
  rbx 0x1e               30                     r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640                r10 0x743840           7616576                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff717637040    0x00007ff71763150c
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff717637040
0x5ffe80:    0x0000000000000001    0x00007ff7176310c9
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x80    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `rsp` held 6290992 (in hex `0x5ffe30`). The processor calculates 6290992 + 32 = 6291024 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe30` and is now `0x5ffe50`. `rip` was `0x7ff717631475` and is now `0x7ff717631479`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 42 of 164, line 66: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff717631479 <Add_Front.Add_Front_Pop_Registers+4>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x743880           7616640                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763147a     <Add_Front.Add_Fron…
* rbx 0x7ff717637040     140699226042432        r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640                r10 0x743840           7616576                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71763150c    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff717637040    0x0000000000000001
0x5ffe88:    0x00007ff7176310c9    0x00007ff700000002
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x80    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff717637040`. Then `rsp` becomes 8 larger: `0x5ffe50` becomes `0x5ffe58`.
- **Registers:**  `rbx` was `0x1e` and is now `0x7ff717637040`. `rsp` was `0x5ffe50` and is now `0x5ffe58`. `rip` was `0x7ff717631479` and is now `0x7ff71763147a`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe50`. There stood `40 70 63 17 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 43 of 164, line 67: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff71763147a <Add_Front.Add_Front_Pop_Registers+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x743880           7616640                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763150c     <main+34>
  rbx 0x7ff717637040     140699226042432        r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640                r10 0x743840           7616576                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff717637040
0x5ffe80:    0x0000000000000001    0x00007ff7176310c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x80    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff71763150c`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff71763147a` and is now `0x7ff71763150c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `0c 15 63 17 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 44 of 164, line 148: `mov ecx, 40`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff71763150c <main+34>:    mov    ecx,0x28
(gdb) stepi
(gdb) info registers
  rax 0x743880           7616640                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631511     <main+39>
  rbx 0x7ff717637040     140699226042432        r9  0x730070           7536752                eflags 0x206              [ PF IF ]
* rcx 0x28               40                     r10 0x743840           7616576                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff717637040
0x5ffe80:    0x0000000000000001    0x00007ff7176310c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x80    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It puts the number 40 (in hex `0x28`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x730000`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x730000` and is now `0x28`. `rip` was `0x7ff71763150c` and is now `0x7ff717631511`. The instruction is 5 bytes long (`b9 28 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 164, line 149: `call Add_Front`

*put it in front*

```text
(gdb) x/i $rip
=> 0x7ff717631511 <main+39>:    call   0x7ff717631450 <Add_Front.Add_Front_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x743880           7616640                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631450     <Add_Front.Add_Fron…
  rbx 0x7ff717637040     140699226042432        r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x28               40                     r10 0x743840           7616576                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff717631516    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff717637040    0x0000000000000001
0x5ffe88:    0x00007ff7176310c9    0x00007ff700000002
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x80    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff717631516`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Add_Front`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff717631511` and is now `0x7ff717631450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `16 15 63 17 f7 7f 00 00`. As a number that is `0x7ff717631516`.

#### Step 46 of 164, line 55: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff717631450 <Add_Front.Add_Front_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x743880           7616640                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631451     <Add_Front.Add_Fron…
  rbx 0x7ff717637040     140699226042432        r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x28               40                     r10 0x743840           7616576                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff717637040    0x00007ff717631516
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff717637040
0x5ffe80:    0x0000000000000001    0x00007ff7176310c9
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x80    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe58` becomes `0x5ffe50`. Then the number `0x7ff717637040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe50`. `rip` was `0x7ff717631450` and is now `0x7ff717631451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe50`, holds `40 70 63 17 f7 7f 00 00`. As a number that is `0x7ff717637040`.

#### Step 47 of 164, line 56: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff717631451 <Add_Front.Add_Front_Push_Registers+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x743880           7616640                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631455     <Add_Front.Add_Fron…
  rbx 0x7ff717637040     140699226042432        r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x28               40                     r10 0x743840           7616576                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x000000000000001e    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff717637040    0x00007ff717631516
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x80    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 − 32 = 6290992 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe30`. `rip` was `0x7ff717631451` and is now `0x7ff717631455`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 48 of 164, line 57: `mov ebx, ecx`

*keep the number*

```text
(gdb) x/i $rip
=> 0x7ff717631455 <Add_Front.Add_Front_Push_Registers+5>:    mov    ebx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x743880           7616640                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631457     <Add_Front.Add_Fron…
* rbx 0x28               40                     r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x28               40                     r10 0x743840           7616576                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x000000000000001e    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff717637040    0x00007ff717631516
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x80    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It copies 4 bytes from `ecx` into `ebx`. The number is 40 (in hex `0x28`). Before, `ebx` held `0x17637040`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff717637040` and is now `0x28`. `rip` was `0x7ff717631455` and is now `0x7ff717631457`. The instruction is 2 bytes long (`89 cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 164, line 58: `mov ecx, Node_size`

*load the size of one node*

```text
(gdb) x/i $rip
=> 0x7ff717631457 <Add_Front.Add_Front_Push_Registers+7>:    mov    ecx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x743880           7616640                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763145c     <Add_Front.Add_Fron…
  rbx 0x28               40                     r9  0x730070           7536752                eflags 0x206              [ PF IF ]
* rcx 0x10               16                     r10 0x743840           7616576                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x000000000000001e    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff717637040    0x00007ff717631516
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x80    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It puts the number 16 (in hex `0x10`) into `ecx`. That fills 4 bytes. Before, `ecx` held 40 (in hex `0x28`). That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x28` and is now `0x10`. `rip` was `0x7ff717631457` and is now `0x7ff71763145c`. The instruction is 5 bytes long (`b9 10 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 164, line 59: `call malloc`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x7ff71763145c <Add_Front.Add_Front_Push_Registers+12>:    call   0x7ff7176328d8 <malloc>
(gdb) nexti
(gdb) info registers
* rax 0x7438c0           7616704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631461     <Add_Front.Add_Fron…
  rbx 0x28               40                     r9  0x730070           7536752                eflags 0x206              [ PF IF ]
* rcx 0x730000           7536640              * r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff717637040    0x00007ff717631516
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x80    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `malloc`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 7616704 (in hex `0x7438c0`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x743880` and is now `0x7438c0`. `rcx` was `0x10` and is now `0x730000`. `r10` was `0x743840` and is now `0x1`. `rip` was `0x7ff71763145c` and is now `0x7ff717631461`. The instruction is 5 bytes long (`e8 77 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 51 of 164, line 60: `mov [rax+Node.number], ebx`

*store the number*

```text
(gdb) x/i $rip
=> 0x7ff717631461 <Add_Front.Add_Front_Push_Registers+17>:    mov    DWORD PTR [rax+0x8],ebx
(gdb) x/4xb 0x7438c8
0x7438c8:    0x0d    0xf0    0xad    0xba
(gdb) stepi
(gdb) info registers
  rax 0x7438c0           7616704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631464     <Add_Front.Add_Fron…
  rbx 0x28               40                     r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff717637040    0x00007ff717631516
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/4xb 0x7438c8
0x7438c8:    0x28    0x00    0x00    0x00
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x80    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds 7616704 (in hex `0x7438c0`). It calculates `rax+0x8` and gets `0x7438c8`. It copies 4 bytes from `ebx` into the memory at `[rax+Node.number]`. The number is 40 (in hex `0x28`). Before, the memory at `[rax+Node.number]` held `0xbaadf00d`. That old number is gone now. `ebx` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff717631461` and is now `0x7ff717631464`. The instruction is 3 bytes long (`89 58 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7438c8` were `0d f0 ad ba` and are now `28 00 00 00`. The lowest byte stands first. As a number that is 40 (in hex `0x28`).

#### Step 52 of 164, line 61: `mov r10, [First]`

*load address of the old first one*

```text
(gdb) x/i $rip
=> 0x7ff717631464 <Add_Front.Add_Front_Push_Registers+20>:    mov    r10,QWORD PTR [rip+0x1b95]        # 0x7ff717633000 <__data_start__>
(gdb) x/8xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x80    0x38    0x74    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7438c0           7616704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763146b     <Add_Front.Add_Fron…
  rbx 0x28               40                     r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640              * r10 0x743880           7616640                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff717637040    0x00007ff717631516
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/8xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x80    0x38    0x74    0x00    0x00    0x00    0x00    0x00
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x80    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff717633000`. That is the place that we call `First`. It copies 8 bytes from the memory at `[First]` into `r10`. The number is 7616640 (in hex `0x743880`). Before, `r10` held `1`. That old number is gone now. The memory at `[First]` still holds its number, because `mov` only copies.
- **Registers:**  `r10` was `0x1` and is now `0x743880`. `rip` was `0x7ff717631464` and is now `0x7ff71763146b`. The instruction is 7 bytes long (`4c 8b 15 95 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff717633000` (`First`): `80 38 74 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 7616640 (in hex `0x743880`).

#### Step 53 of 164, line 62: `mov [rax+Node.next], r10`

*it comes behind the new one*

```text
(gdb) x/i $rip
=> 0x7ff71763146b <Add_Front.Add_Front_Push_Registers+27>:    mov    QWORD PTR [rax],r10
(gdb) x/8xb 0x7438c0
0x7438c0:    0x0d    0xf0    0xad    0xba    0x0d    0xf0    0xad    0xba
(gdb) stepi
(gdb) info registers
  rax 0x7438c0           7616704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763146e     <Add_Front.Add_Fron…
  rbx 0x28               40                     r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640                r10 0x743880           7616640                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff717637040    0x00007ff717631516
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/8xb 0x7438c0
0x7438c0:    0x80    0x38    0x74    0x00    0x00    0x00    0x00    0x00
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x80    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds 7616704 (in hex `0x7438c0`). That is the address: `0x7438c0`. It copies 8 bytes from `r10` into the memory at `[rax+Node.next]`. The number is 7616640 (in hex `0x743880`). Before, the memory at `[rax+Node.next]` held `0xbaadf00dbaadf00d`. That old number is gone now. `r10` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff71763146b` and is now `0x7ff71763146e`. The instruction is 3 bytes long (`4c 89 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7438c0` were `0d f0 ad ba 0d f0 ad ba` and are now `80 38 74 00 00 00 00 00`. The lowest byte stands first. As a number that is 7616640 (in hex `0x743880`).

#### Step 54 of 164, line 63: `mov [First], rax`

*the new one is the first now*

```text
(gdb) x/i $rip
=> 0x7ff71763146e <Add_Front.Add_Front_Push_Registers+30>:    mov    QWORD PTR [rip+0x1b8b],rax        # 0x7ff717633000 <__data_start__>
(gdb) x/8xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0x80    0x38    0x74    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7438c0           7616704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631475     <Add_Front.Add_Fron…
  rbx 0x28               40                     r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640                r10 0x743880           7616640                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff717637040    0x00007ff717631516
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/8xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff717633000`. That is the place that we call `First`. It copies 8 bytes from `rax` into the memory at `[First]`. The number is 7616704 (in hex `0x7438c0`). Before, the memory at `[First]` held `0x743880`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff71763146e` and is now `0x7ff717631475`. The instruction is 7 bytes long (`48 89 05 8b 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff717633000` (`First`) were `80 38 74 00 00 00 00 00` and are now `c0 38 74 00 00 00 00 00`. The lowest byte stands first. As a number that is 7616704 (in hex `0x7438c0`).

#### Step 55 of 164, line 65: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff717631475 <Add_Front.Add_Front_Pop_Registers>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7438c0           7616704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631479     <Add_Front.Add_Fron…
  rbx 0x28               40                     r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640                r10 0x743880           7616640                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff717637040    0x00007ff717631516
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff717637040
0x5ffe80:    0x0000000000000001    0x00007ff7176310c9
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `rsp` held 6290992 (in hex `0x5ffe30`). The processor calculates 6290992 + 32 = 6291024 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe30` and is now `0x5ffe50`. `rip` was `0x7ff717631475` and is now `0x7ff717631479`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 56 of 164, line 66: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff717631479 <Add_Front.Add_Front_Pop_Registers+4>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x7438c0           7616704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763147a     <Add_Front.Add_Fron…
* rbx 0x7ff717637040     140699226042432        r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640                r10 0x743880           7616640                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff717631516    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff717637040    0x0000000000000001
0x5ffe88:    0x00007ff7176310c9    0x00007ff700000002
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff717637040`. Then `rsp` becomes 8 larger: `0x5ffe50` becomes `0x5ffe58`.
- **Registers:**  `rbx` was `0x28` and is now `0x7ff717637040`. `rsp` was `0x5ffe50` and is now `0x5ffe58`. `rip` was `0x7ff717631479` and is now `0x7ff71763147a`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe50`. There stood `40 70 63 17 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 57 of 164, line 67: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff71763147a <Add_Front.Add_Front_Pop_Registers+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7438c0           7616704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631516     <main+44>
  rbx 0x7ff717637040     140699226042432        r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640                r10 0x743880           7616640                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff717637040
0x5ffe80:    0x0000000000000001    0x00007ff7176310c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff717631516`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff71763147a` and is now `0x7ff717631516`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `16 15 63 17 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 58 of 164, line 150: `call Show_Chain`

*show the chain*

```text
(gdb) x/i $rip
=> 0x7ff717631516 <main+44>:    call   0x7ff71763147b <Show_Chain.Show_Chain_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7438c0           7616704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763147b     <Show_Chain.Show_Ch…
  rbx 0x7ff717637040     140699226042432        r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640                r10 0x743880           7616640                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71763151b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff717637040    0x0000000000000001
0x5ffe88:    0x00007ff7176310c9    0x00007ff700000002
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff71763151b`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Chain`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff717631516` and is now `0x7ff71763147b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `1b 15 63 17 f7 7f 00 00`. As a number that is `0x7ff71763151b`.

#### Step 59 of 164, line 79: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff71763147b <Show_Chain.Show_Chain_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7438c0           7616704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763147c     <Show_Chain.Show_Ch…
  rbx 0x7ff717637040     140699226042432        r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640                r10 0x743880           7616640                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff717637040    0x00007ff71763151b
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff717637040
0x5ffe80:    0x0000000000000001    0x00007ff7176310c9
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe58` becomes `0x5ffe50`. Then the number `0x7ff717637040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe50`. `rip` was `0x7ff71763147b` and is now `0x7ff71763147c`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe50`, holds `40 70 63 17 f7 7f 00 00`. As a number that is `0x7ff717637040`.

#### Step 60 of 164, line 80: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff71763147c <Show_Chain.Show_Chain_Push_Registers+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7438c0           7616704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631480     <Show_Chain.Show_Ch…
  rbx 0x7ff717637040     140699226042432        r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640                r10 0x743880           7616640                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff717637040    0x00007ff71763151b
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 − 32 = 6290992 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe30`. `rip` was `0x7ff71763147c` and is now `0x7ff717631480`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 61 of 164, line 81: `mov rbx, [First]`

*begin with the first node*

```text
(gdb) x/i $rip
=> 0x7ff717631480 <Show_Chain.Show_Chain_Push_Registers+5>:    mov    rbx,QWORD PTR [rip+0x1b79]        # 0x7ff717633000 <__data_start__>
(gdb) x/8xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7438c0           7616704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631487     <Show_Chain.Show_Ch…
* rbx 0x7438c0           7616704                r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640                r10 0x743880           7616640                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff717637040    0x00007ff71763151b
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/8xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff717633000`. That is the place that we call `First`. It copies 8 bytes from the memory at `[First]` into `rbx`. The number is 7616704 (in hex `0x7438c0`). Before, `rbx` held `0x7ff717637040`. That old number is gone now. The memory at `[First]` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x7ff717637040` and is now `0x7438c0`. `rip` was `0x7ff717631480` and is now `0x7ff717631487`. The instruction is 7 bytes long (`48 8b 1d 79 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff717633000` (`First`): `c0 38 74 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 7616704 (in hex `0x7438c0`).

#### Step 62 of 164, line 83: `cmp rbx, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff717631487 <Show_Chain.Show_Chain_Next>:    cmp    rbx,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7438c0           7616704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763148b     <Show_Chain.Show_Ch…
  rbx 0x7438c0           7616704                r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640                r10 0x743880           7616640                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff717637040    0x00007ff71763151b
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `rbx`, which holds 7616704 (in hex `0x7438c0`), with the number `0`. Secretly it subtracts: 7616704 − 0 = 7616704. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff717631487` and is now `0x7ff71763148b`. The instruction is 4 bytes long (`48 83 fb 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 164, line 84: `je .Show_Chain_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff71763148b <Show_Chain.Show_Chain_Next+4>:    je     0x7ff7176314a1 <Show_Chain.Show_Chain_Done>
(gdb) stepi
(gdb) info registers
  rax 0x7438c0           7616704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763148d     <Show_Chain.Show_Ch…
  rbx 0x7438c0           7616704                r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640                r10 0x743880           7616640                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff717637040    0x00007ff71763151b
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff71763148b` and is now `0x7ff71763148d`. The instruction is 2 bytes long (`74 14`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 164, line 85: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff71763148d <Show_Chain.Show_Chain_Next+6>:    lea    rcx,[rip+0x1b74]        # 0x7ff717633008 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x7438c0           7616704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631494     <Show_Chain.Show_Ch…
  rbx 0x7438c0           7616704                r9  0x730070           7536752                eflags 0x206              [ PF IF ]
* rcx 0x7ff717633008     140699226025992        r10 0x743880           7616640                cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff717637040    0x00007ff71763151b
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff717633008` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x730000` and is now `0x7ff717633008`. `rip` was `0x7ff71763148d` and is now `0x7ff717631494`. The instruction is 7 bytes long (`48 8d 0d 74 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 164, line 86: `mov edx, [rbx+Node.number]`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff717631494 <Show_Chain.Show_Chain_Next+13>:    mov    edx,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x7438c8
0x7438c8:    0x28    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7438c0           7616704                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631497     <Show_Chain.Show_Ch…
  rbx 0x7438c0           7616704                r9  0x730070           7536752                eflags 0x206              [ PF IF ]
  rcx 0x7ff717633008     140699226025992        r10 0x743880           7616640                cs     0x33               51
* rdx 0x28               40                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff717637040    0x00007ff71763151b
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/4xb 0x7438c8
0x7438c8:    0x28    0x00    0x00    0x00
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds 7616704 (in hex `0x7438c0`). It calculates `rbx+0x8` and gets `0x7438c8`. It copies 4 bytes from the memory at `[rbx+Node.number]` into `edx`. The number is 40 (in hex `0x28`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[rbx+Node.number]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x28`. `rip` was `0x7ff717631494` and is now `0x7ff717631497`. The instruction is 3 bytes long (`8b 53 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7438c8`: `28 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 40 (in hex `0x28`).

#### Step 66 of 164, line 87: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff717631497 <Show_Chain.Show_Chain_Next+16>:    call   0x7ff717632680 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763149c     <Show_Chain.Show_Ch…
  rbx 0x7438c0           7616704              * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffd80           6290816              * r10 0x1                1                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x0000000000000028
0x5ffe40:    0x7ffffffffffffffc    0x0000000000730070
0x5ffe50:    0x00007ff717637040    0x00007ff71763151b
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7438c0` and is now `0x3`. `rcx` was `0x7ff717633008` and is now `0x5ffd80`. `rdx` was `0x28` and is now `0x10000`. `r9` was `0x730070` and is now `0x2042`. `r10` was `0x743880` and is now `0x1`. `r11` was `0x1` and is now `0x5ffc80`. `rip` was `0x7ff717631497` and is now `0x7ff71763149c`. The instruction is 5 bytes long (`e8 e4 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 67 of 164, line 88: `mov rbx, [rbx+Node.next]`

*go to the next node*

```text
(gdb) x/i $rip
=> 0x7ff71763149c <Show_Chain.Show_Chain_Next+21>:    mov    rbx,QWORD PTR [rbx]
(gdb) x/8xb 0x7438c0
0x7438c0:    0x80    0x38    0x74    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763149f     <Show_Chain.Show_Ch…
* rbx 0x743880           7616640                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd80           6290816                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x0000000000000028
0x5ffe40:    0x7ffffffffffffffc    0x0000000000730070
0x5ffe50:    0x00007ff717637040    0x00007ff71763151b
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/8xb 0x7438c0
0x7438c0:    0x80    0x38    0x74    0x00    0x00    0x00    0x00    0x00
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds 7616704 (in hex `0x7438c0`). That is the address: `0x7438c0`. It copies 8 bytes from the memory at `[rbx+Node.next]` into `rbx`. The number is 7616640 (in hex `0x743880`). Before, `rbx` held `0x7438c0`. That old number is gone now. The memory at `[rbx+Node.next]` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x7438c0` and is now `0x743880`. `rip` was `0x7ff71763149c` and is now `0x7ff71763149f`. The instruction is 3 bytes long (`48 8b 1b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7438c0`: `80 38 74 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 7616640 (in hex `0x743880`).

#### Step 68 of 164, line 89: `jmp .Show_Chain_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x7ff71763149f <Show_Chain.Show_Chain_Next+24>:    jmp    0x7ff717631487 <Show_Chain.Show_Chain_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631487     <Show_Chain.Show_Ch…
  rbx 0x743880           7616640                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd80           6290816                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x0000000000000028
0x5ffe40:    0x7ffffffffffffffc    0x0000000000730070
0x5ffe50:    0x00007ff717637040    0x00007ff71763151b
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** This jump asks nothing. It always goes to `.Show_Chain_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff71763149f` and is now `0x7ff717631487`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 164, line 83: `cmp rbx, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff717631487 <Show_Chain.Show_Chain_Next>:    cmp    rbx,0x0
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763148b     <Show_Chain.Show_Ch…
  rbx 0x743880           7616640                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd80           6290816                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x0000000000000028
0x5ffe40:    0x7ffffffffffffffc    0x0000000000730070
0x5ffe50:    0x00007ff717637040    0x00007ff71763151b
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `rbx`, which holds 7616640 (in hex `0x743880`), with the number `0`. Secretly it subtracts: 7616640 − 0 = 7616640. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff717631487` and is now `0x7ff71763148b`. The instruction is 4 bytes long (`48 83 fb 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 164, line 84: `je .Show_Chain_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff71763148b <Show_Chain.Show_Chain_Next+4>:    je     0x7ff7176314a1 <Show_Chain.Show_Chain_Done>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763148d     <Show_Chain.Show_Ch…
  rbx 0x743880           7616640                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd80           6290816                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x0000000000000028
0x5ffe40:    0x7ffffffffffffffc    0x0000000000730070
0x5ffe50:    0x00007ff717637040    0x00007ff71763151b
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff71763148b` and is now `0x7ff71763148d`. The instruction is 2 bytes long (`74 14`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 164, line 85: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff71763148d <Show_Chain.Show_Chain_Next+6>:    lea    rcx,[rip+0x1b74]        # 0x7ff717633008 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631494     <Show_Chain.Show_Ch…
  rbx 0x743880           7616640                r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff717633008     140699226025992        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x0000000000000028
0x5ffe40:    0x7ffffffffffffffc    0x0000000000730070
0x5ffe50:    0x00007ff717637040    0x00007ff71763151b
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff717633008` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffd80` and is now `0x7ff717633008`. `rip` was `0x7ff71763148d` and is now `0x7ff717631494`. The instruction is 7 bytes long (`48 8d 0d 74 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 164, line 86: `mov edx, [rbx+Node.number]`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff717631494 <Show_Chain.Show_Chain_Next+13>:    mov    edx,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x743888
0x743888:    0x1e    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631497     <Show_Chain.Show_Ch…
  rbx 0x743880           7616640                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff717633008     140699226025992        r10 0x1                1                      cs     0x33               51
* rdx 0x1e               30                     r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x0000000000000028
0x5ffe40:    0x7ffffffffffffffc    0x0000000000730070
0x5ffe50:    0x00007ff717637040    0x00007ff71763151b
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/4xb 0x743888
0x743888:    0x1e    0x00    0x00    0x00
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds 7616640 (in hex `0x743880`). It calculates `rbx+0x8` and gets `0x743888`. It copies 4 bytes from the memory at `[rbx+Node.number]` into `edx`. The number is 30 (in hex `0x1e`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[rbx+Node.number]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x1e`. `rip` was `0x7ff717631494` and is now `0x7ff717631497`. The instruction is 3 bytes long (`8b 53 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x743888`: `1e 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 30 (in hex `0x1e`).

#### Step 73 of 164, line 87: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff717631497 <Show_Chain.Show_Chain_Next+16>:    call   0x7ff717632680 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763149c     <Show_Chain.Show_Ch…
  rbx 0x743880           7616640                r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffd80           6290816              * r10 0x5ffa4e           6289998                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x000000000000001e
0x5ffe40:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe50:    0x00007ff717637040    0x00007ff71763151b
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff717633008` and is now `0x5ffd80`. `rdx` was `0x1e` and is now `0x10000`. `r10` was `0x1` and is now `0x5ffa4e`. `rip` was `0x7ff717631497` and is now `0x7ff71763149c`. The instruction is 5 bytes long (`e8 e4 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 74 of 164, line 88: `mov rbx, [rbx+Node.next]`

*go to the next node*

```text
(gdb) x/i $rip
=> 0x7ff71763149c <Show_Chain.Show_Chain_Next+21>:    mov    rbx,QWORD PTR [rbx]
(gdb) x/8xb 0x743880
0x743880:    0x40    0x38    0x74    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763149f     <Show_Chain.Show_Ch…
* rbx 0x743840           7616576                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x000000000000001e
0x5ffe40:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe50:    0x00007ff717637040    0x00007ff71763151b
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/8xb 0x743880
0x743880:    0x40    0x38    0x74    0x00    0x00    0x00    0x00    0x00
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds 7616640 (in hex `0x743880`). That is the address: `0x743880`. It copies 8 bytes from the memory at `[rbx+Node.next]` into `rbx`. The number is 7616576 (in hex `0x743840`). Before, `rbx` held `0x743880`. That old number is gone now. The memory at `[rbx+Node.next]` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x743880` and is now `0x743840`. `rip` was `0x7ff71763149c` and is now `0x7ff71763149f`. The instruction is 3 bytes long (`48 8b 1b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x743880`: `40 38 74 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 7616576 (in hex `0x743840`).

#### Step 75 of 164, line 89: `jmp .Show_Chain_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x7ff71763149f <Show_Chain.Show_Chain_Next+24>:    jmp    0x7ff717631487 <Show_Chain.Show_Chain_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631487     <Show_Chain.Show_Ch…
  rbx 0x743840           7616576                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x000000000000001e
0x5ffe40:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe50:    0x00007ff717637040    0x00007ff71763151b
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** This jump asks nothing. It always goes to `.Show_Chain_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff71763149f` and is now `0x7ff717631487`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 164, line 83: `cmp rbx, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff717631487 <Show_Chain.Show_Chain_Next>:    cmp    rbx,0x0
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763148b     <Show_Chain.Show_Ch…
  rbx 0x743840           7616576                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x000000000000001e
0x5ffe40:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe50:    0x00007ff717637040    0x00007ff71763151b
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `rbx`, which holds 7616576 (in hex `0x743840`), with the number `0`. Secretly it subtracts: 7616576 − 0 = 7616576. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff717631487` and is now `0x7ff71763148b`. The instruction is 4 bytes long (`48 83 fb 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 164, line 84: `je .Show_Chain_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff71763148b <Show_Chain.Show_Chain_Next+4>:    je     0x7ff7176314a1 <Show_Chain.Show_Chain_Done>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763148d     <Show_Chain.Show_Ch…
  rbx 0x743840           7616576                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x000000000000001e
0x5ffe40:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe50:    0x00007ff717637040    0x00007ff71763151b
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff71763148b` and is now `0x7ff71763148d`. The instruction is 2 bytes long (`74 14`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 164, line 85: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff71763148d <Show_Chain.Show_Chain_Next+6>:    lea    rcx,[rip+0x1b74]        # 0x7ff717633008 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631494     <Show_Chain.Show_Ch…
  rbx 0x743840           7616576                r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff717633008     140699226025992        r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x000000000000001e
0x5ffe40:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe50:    0x00007ff717637040    0x00007ff71763151b
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff717633008` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffd80` and is now `0x7ff717633008`. `rip` was `0x7ff71763148d` and is now `0x7ff717631494`. The instruction is 7 bytes long (`48 8d 0d 74 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 164, line 86: `mov edx, [rbx+Node.number]`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff717631494 <Show_Chain.Show_Chain_Next+13>:    mov    edx,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x743848
0x743848:    0x14    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631497     <Show_Chain.Show_Ch…
  rbx 0x743840           7616576                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff717633008     140699226025992        r10 0x5ffa4e           6289998                cs     0x33               51
* rdx 0x14               20                     r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x000000000000001e
0x5ffe40:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe50:    0x00007ff717637040    0x00007ff71763151b
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/4xb 0x743848
0x743848:    0x14    0x00    0x00    0x00
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds 7616576 (in hex `0x743840`). It calculates `rbx+0x8` and gets `0x743848`. It copies 4 bytes from the memory at `[rbx+Node.number]` into `edx`. The number is 20 (in hex `0x14`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[rbx+Node.number]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x14`. `rip` was `0x7ff717631494` and is now `0x7ff717631497`. The instruction is 3 bytes long (`8b 53 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x743848`: `14 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 20 (in hex `0x14`).

#### Step 80 of 164, line 87: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff717631497 <Show_Chain.Show_Chain_Next+16>:    call   0x7ff717632680 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763149c     <Show_Chain.Show_Ch…
  rbx 0x743840           7616576                r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x0000000000000014
0x5ffe40:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe50:    0x00007ff717637040    0x00007ff71763151b
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff717633008` and is now `0x5ffd80`. `rdx` was `0x14` and is now `0x10000`. `rip` was `0x7ff717631497` and is now `0x7ff71763149c`. The instruction is 5 bytes long (`e8 e4 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 81 of 164, line 88: `mov rbx, [rbx+Node.next]`

*go to the next node*

```text
(gdb) x/i $rip
=> 0x7ff71763149c <Show_Chain.Show_Chain_Next+21>:    mov    rbx,QWORD PTR [rbx]
(gdb) x/8xb 0x743840
0x743840:    0x30    0xdf    0x73    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763149f     <Show_Chain.Show_Ch…
* rbx 0x73df30           7593776                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x0000000000000014
0x5ffe40:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe50:    0x00007ff717637040    0x00007ff71763151b
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/8xb 0x743840
0x743840:    0x30    0xdf    0x73    0x00    0x00    0x00    0x00    0x00
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds 7616576 (in hex `0x743840`). That is the address: `0x743840`. It copies 8 bytes from the memory at `[rbx+Node.next]` into `rbx`. The number is 7593776 (in hex `0x73df30`). Before, `rbx` held `0x743840`. That old number is gone now. The memory at `[rbx+Node.next]` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x743840` and is now `0x73df30`. `rip` was `0x7ff71763149c` and is now `0x7ff71763149f`. The instruction is 3 bytes long (`48 8b 1b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x743840`: `30 df 73 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 7593776 (in hex `0x73df30`).

#### Step 82 of 164, line 89: `jmp .Show_Chain_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x7ff71763149f <Show_Chain.Show_Chain_Next+24>:    jmp    0x7ff717631487 <Show_Chain.Show_Chain_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631487     <Show_Chain.Show_Ch…
  rbx 0x73df30           7593776                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x0000000000000014
0x5ffe40:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe50:    0x00007ff717637040    0x00007ff71763151b
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** This jump asks nothing. It always goes to `.Show_Chain_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff71763149f` and is now `0x7ff717631487`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 164, line 83: `cmp rbx, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff717631487 <Show_Chain.Show_Chain_Next>:    cmp    rbx,0x0
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763148b     <Show_Chain.Show_Ch…
  rbx 0x73df30           7593776                r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x0000000000000014
0x5ffe40:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe50:    0x00007ff717637040    0x00007ff71763151b
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `rbx`, which holds 7593776 (in hex `0x73df30`), with the number `0`. Secretly it subtracts: 7593776 − 0 = 7593776. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff717631487` and is now `0x7ff71763148b`. The instruction is 4 bytes long (`48 83 fb 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 164, line 84: `je .Show_Chain_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff71763148b <Show_Chain.Show_Chain_Next+4>:    je     0x7ff7176314a1 <Show_Chain.Show_Chain_Done>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763148d     <Show_Chain.Show_Ch…
  rbx 0x73df30           7593776                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x0000000000000014
0x5ffe40:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe50:    0x00007ff717637040    0x00007ff71763151b
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff71763148b` and is now `0x7ff71763148d`. The instruction is 2 bytes long (`74 14`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 85 of 164, line 85: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff71763148d <Show_Chain.Show_Chain_Next+6>:    lea    rcx,[rip+0x1b74]        # 0x7ff717633008 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631494     <Show_Chain.Show_Ch…
  rbx 0x73df30           7593776                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x7ff717633008     140699226025992        r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x0000000000000014
0x5ffe40:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe50:    0x00007ff717637040    0x00007ff71763151b
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff717633008` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffd80` and is now `0x7ff717633008`. `rip` was `0x7ff71763148d` and is now `0x7ff717631494`. The instruction is 7 bytes long (`48 8d 0d 74 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 86 of 164, line 86: `mov edx, [rbx+Node.number]`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff717631494 <Show_Chain.Show_Chain_Next+13>:    mov    edx,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x73df38
0x73df38:    0x0a    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631497     <Show_Chain.Show_Ch…
  rbx 0x73df30           7593776                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff717633008     140699226025992        r10 0x5ffa4e           6289998                cs     0x33               51
* rdx 0xa                10                     r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x0000000000000014
0x5ffe40:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe50:    0x00007ff717637040    0x00007ff71763151b
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/4xb 0x73df38
0x73df38:    0x0a    0x00    0x00    0x00
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds 7593776 (in hex `0x73df30`). It calculates `rbx+0x8` and gets `0x73df38`. It copies 4 bytes from the memory at `[rbx+Node.number]` into `edx`. The number is 10 (in hex `0xa`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[rbx+Node.number]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0xa`. `rip` was `0x7ff717631494` and is now `0x7ff717631497`. The instruction is 3 bytes long (`8b 53 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x73df38`: `0a 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 10 (in hex `0xa`).

#### Step 87 of 164, line 87: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff717631497 <Show_Chain.Show_Chain_Next+16>:    call   0x7ff717632680 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763149c     <Show_Chain.Show_Ch…
  rbx 0x73df30           7593776                r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x000000000000000a
0x5ffe40:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe50:    0x00007ff717637040    0x00007ff71763151b
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff717633008` and is now `0x5ffd80`. `rdx` was `0xa` and is now `0x10000`. `rip` was `0x7ff717631497` and is now `0x7ff71763149c`. The instruction is 5 bytes long (`e8 e4 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 88 of 164, line 88: `mov rbx, [rbx+Node.next]`

*go to the next node*

```text
(gdb) x/i $rip
=> 0x7ff71763149c <Show_Chain.Show_Chain_Next+21>:    mov    rbx,QWORD PTR [rbx]
(gdb) x/8xb 0x73df30
0x73df30:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763149f     <Show_Chain.Show_Ch…
* rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x000000000000000a
0x5ffe40:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe50:    0x00007ff717637040    0x00007ff71763151b
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/8xb 0x73df30
0x73df30:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds 7593776 (in hex `0x73df30`). That is the address: `0x73df30`. It copies 8 bytes from the memory at `[rbx+Node.next]` into `rbx`. The number is `0`. Before, `rbx` held `0x73df30`. That old number is gone now. The memory at `[rbx+Node.next]` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x73df30` and is now `0x0`. `rip` was `0x7ff71763149c` and is now `0x7ff71763149f`. The instruction is 3 bytes long (`48 8b 1b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x73df30`: `00 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 89 of 164, line 89: `jmp .Show_Chain_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x7ff71763149f <Show_Chain.Show_Chain_Next+24>:    jmp    0x7ff717631487 <Show_Chain.Show_Chain_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631487     <Show_Chain.Show_Ch…
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x000000000000000a
0x5ffe40:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe50:    0x00007ff717637040    0x00007ff71763151b
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** This jump asks nothing. It always goes to `.Show_Chain_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff71763149f` and is now `0x7ff717631487`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 164, line 83: `cmp rbx, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff717631487 <Show_Chain.Show_Chain_Next>:    cmp    rbx,0x0
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763148b     <Show_Chain.Show_Ch…
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x000000000000000a
0x5ffe40:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe50:    0x00007ff717637040    0x00007ff71763151b
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff717631487` and is now `0x7ff71763148b`. The instruction is 4 bytes long (`48 83 fb 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 164, line 84: `je .Show_Chain_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff71763148b <Show_Chain.Show_Chain_Next+4>:    je     0x7ff7176314a1 <Show_Chain.Show_Chain_Done>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7176314a1     <Show_Chain.Show_Ch…
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x000000000000000a
0x5ffe40:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe50:    0x00007ff717637040    0x00007ff71763151b
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Chain_Done`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff71763148b` and is now `0x7ff7176314a1`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 164, line 91: `mov ecx, 10`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff7176314a1 <Show_Chain.Show_Chain_Done>:    mov    ecx,0xa
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7176314a6     <Show_Chain.Show_Ch…
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
* rcx 0xa                10                     r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x000000000000000a
0x5ffe40:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe50:    0x00007ff717637040    0x00007ff71763151b
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It puts the number 10 (in hex `0xa`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffd80`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffd80` and is now `0xa`. `rip` was `0x7ff7176314a1` and is now `0x7ff7176314a6`. The instruction is 5 bytes long (`b9 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 93 of 164, line 92: `call putchar`

*end the line*

```text
(gdb) x/i $rip
=> 0x7ff7176314a6 <Show_Chain.Show_Chain_Done+5>:    call   0x7ff717632810 <putchar>
(gdb) nexti
(gdb) info registers
* rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7176314ab     <Show_Chain.Show_Ch…
  rbx 0x0                0                    * r9  0x1                1                    * eflags 0x202              [ IF ]
* rcx 0x5ffde0           6290912              * r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x000000000000000a
0x5ffe40:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe50:    0x00007ff717637040    0x00007ff71763151b
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `putchar`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0xa`. `rcx` was `0xa` and is now `0x5ffde0`. `r9` was `0x2042` and is now `0x1`. `r10` was `0x5ffa4e` and is now `0x7ffd15fe9e80`. `rip` was `0x7ff7176314a6` and is now `0x7ff7176314ab`. The instruction is 5 bytes long (`e8 65 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 94 of 164, line 94: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7176314ab <Show_Chain.Show_Chain_Pop_Registers>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7176314af     <Show_Chain.Show_Ch…
  rbx 0x0                0                      r9  0x1                1                    * eflags 0x206              [ PF IF ]
  rcx 0x5ffde0           6290912                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff717637040    0x00007ff71763151b
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff717637040
0x5ffe80:    0x0000000000000001    0x00007ff7176310c9
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `rsp` held 6290992 (in hex `0x5ffe30`). The processor calculates 6290992 + 32 = 6291024 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe30` and is now `0x5ffe50`. `rip` was `0x7ff7176314ab` and is now `0x7ff7176314af`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 95 of 164, line 95: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7176314af <Show_Chain.Show_Chain_Pop_Registers+4>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7176314b0     <Show_Chain.Show_Ch…
* rbx 0x7ff717637040     140699226042432        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x5ffde0           6290912                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71763151b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff717637040    0x0000000000000001
0x5ffe88:    0x00007ff7176310c9    0x00007ff700000002
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff717637040`. Then `rsp` becomes 8 larger: `0x5ffe50` becomes `0x5ffe58`.
- **Registers:**  `rbx` was `0x0` and is now `0x7ff717637040`. `rsp` was `0x5ffe50` and is now `0x5ffe58`. `rip` was `0x7ff7176314af` and is now `0x7ff7176314b0`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe50`. There stood `40 70 63 17 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 96 of 164, line 96: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7176314b0 <Show_Chain.Show_Chain_Pop_Registers+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763151b     <main+49>
  rbx 0x7ff717637040     140699226042432        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x5ffde0           6290912                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff717637040
0x5ffe80:    0x0000000000000001    0x00007ff7176310c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff71763151b`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff7176314b0` and is now `0x7ff71763151b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `1b 15 63 17 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 97 of 164, line 151: `mov ecx, 20`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff71763151b <main+49>:    mov    ecx,0x14
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631520     <main+54>
  rbx 0x7ff717637040     140699226042432        r9  0x1                1                      eflags 0x206              [ PF IF ]
* rcx 0x14               20                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff717637040
0x5ffe80:    0x0000000000000001    0x00007ff7176310c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It puts the number 20 (in hex `0x14`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffde0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffde0` and is now `0x14`. `rip` was `0x7ff71763151b` and is now `0x7ff717631520`. The instruction is 5 bytes long (`b9 14 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 98 of 164, line 152: `call Remove`

*take it out*

```text
(gdb) x/i $rip
=> 0x7ff717631520 <main+54>:    call   0x7ff7176314b1 <Remove.Remove_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7176314b1     <Remove.Remove_Push…
  rbx 0x7ff717637040     140699226042432        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x14               20                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff717631525    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff717637040    0x0000000000000001
0x5ffe88:    0x00007ff7176310c9    0x00007ff700000002
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff717631525`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Remove`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff717631520` and is now `0x7ff7176314b1`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `25 15 63 17 f7 7f 00 00`. As a number that is `0x7ff717631525`.

#### Step 99 of 164, line 108: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7176314b1 <Remove.Remove_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7176314b2     <Remove.Remove_Push…
  rbx 0x7ff717637040     140699226042432        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x14               20                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff717637040    0x00007ff717631525
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff717637040
0x5ffe80:    0x0000000000000001    0x00007ff7176310c9
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe58` becomes `0x5ffe50`. Then the number `0x7ff717637040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe50`. `rip` was `0x7ff7176314b1` and is now `0x7ff7176314b2`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe50`, holds `40 70 63 17 f7 7f 00 00`. As a number that is `0x7ff717637040`.

#### Step 100 of 164, line 109: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7176314b2 <Remove.Remove_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7176314b4     <Remove.Remove_Push…
  rbx 0x7ff717637040     140699226042432        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x14               20                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000001    0x00007ff717637040
0x5ffe58:    0x00007ff717631525    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff717637040    0x0000000000000001
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe50` becomes `0x5ffe48`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff7176314b2` and is now `0x7ff7176314b4`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 101 of 164, line 110: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7176314b4 <Remove.Remove_Push_Registers+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7176314b8     <Remove.Remove_Push…
  rbx 0x7ff717637040     140699226042432        r9  0x1                1                    * eflags 0x202              [ IF ]
  rcx 0x14               20                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000000    0x00007ff7176314ab
0x5ffe30:    0x0000000000000028    0x000000000000000a
0x5ffe40:    0x7ffffffffffffffc    0x0000000000000001
0x5ffe50:    0x00007ff717637040    0x00007ff717631525
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `rsp` held 6291016 (in hex `0x5ffe48`). The processor calculates 6291016 − 40 = 6290976 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe20`. `rip` was `0x7ff7176314b4` and is now `0x7ff7176314b8`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 102 of 164, line 111: `lea r12, [First]`

*begin with the first address*

```text
(gdb) x/i $rip
=> 0x7ff7176314b8 <Remove.Remove_Push_Registers+7>:    lea    r12,[rip+0x1b41]        # 0x7ff717633000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7176314bf     <Remove.Remove_Look>
  rbx 0x7ff717637040     140699226042432        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x14               20                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                    * r12 0x7ff717633000     140699226025984        ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000000    0x00007ff7176314ab
0x5ffe30:    0x0000000000000028    0x000000000000000a
0x5ffe40:    0x7ffffffffffffffc    0x0000000000000001
0x5ffe50:    0x00007ff717637040    0x00007ff717631525
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff717633000` goes into `r12`. This is the address of `First`.
- **Registers:**  `r12` was `0x1` and is now `0x7ff717633000`. `rip` was `0x7ff7176314b8` and is now `0x7ff7176314bf`. The instruction is 7 bytes long (`4c 8d 25 41 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 103 of 164, line 113: `mov rbx, [r12]`

*load address of the node*

```text
(gdb) x/i $rip
=> 0x7ff7176314bf <Remove.Remove_Look>:    mov    rbx,QWORD PTR [r12]
(gdb) x/8xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7176314c3     <Remove.Remove_Look…
* rbx 0x7438c0           7616704                r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x14               20                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff717633000     140699226025984        ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000000    0x00007ff7176314ab
0x5ffe30:    0x0000000000000028    0x000000000000000a
0x5ffe40:    0x7ffffffffffffffc    0x0000000000000001
0x5ffe50:    0x00007ff717637040    0x00007ff717631525
(gdb) x/8xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x7ff717633000`. That is the address: `0x7ff717633000`. That is the place that we call `First`. It copies 8 bytes from the memory at `[r12]` into `rbx`. The number is 7616704 (in hex `0x7438c0`). Before, `rbx` held `0x7ff717637040`. That old number is gone now. The memory at `[r12]` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x7ff717637040` and is now `0x7438c0`. `rip` was `0x7ff7176314bf` and is now `0x7ff7176314c3`. The instruction is 4 bytes long (`49 8b 1c 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff717633000` (`First`): `c0 38 74 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 7616704 (in hex `0x7438c0`).

#### Step 104 of 164, line 114: `cmp rbx, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff7176314c3 <Remove.Remove_Look+4>:    cmp    rbx,0x0
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7176314c7     <Remove.Remove_Look…
  rbx 0x7438c0           7616704                r9  0x1                1                    * eflags 0x206              [ PF IF ]
  rcx 0x14               20                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff717633000     140699226025984        ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000000    0x00007ff7176314ab
0x5ffe30:    0x0000000000000028    0x000000000000000a
0x5ffe40:    0x7ffffffffffffffc    0x0000000000000001
0x5ffe50:    0x00007ff717637040    0x00007ff717631525
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `rbx`, which holds 7616704 (in hex `0x7438c0`), with the number `0`. Secretly it subtracts: 7616704 − 0 = 7616704. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7176314c3` and is now `0x7ff7176314c7`. The instruction is 4 bytes long (`48 83 fb 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 105 of 164, line 115: `je .Remove_Pop_Registers`

*yes, the number is not here*

```text
(gdb) x/i $rip
=> 0x7ff7176314c7 <Remove.Remove_Look+8>:    je     0x7ff7176314e2 <Remove.Remove_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7176314c9     <Remove.Remove_Look…
  rbx 0x7438c0           7616704                r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x14               20                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff717633000     140699226025984        ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000000    0x00007ff7176314ab
0x5ffe30:    0x0000000000000028    0x000000000000000a
0x5ffe40:    0x7ffffffffffffffc    0x0000000000000001
0x5ffe50:    0x00007ff717637040    0x00007ff717631525
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7176314c7` and is now `0x7ff7176314c9`. The instruction is 2 bytes long (`74 19`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 106 of 164, line 116: `cmp [rbx+Node.number], ecx`

*is it the right one?*

```text
(gdb) x/i $rip
=> 0x7ff7176314c9 <Remove.Remove_Look+10>:    cmp    DWORD PTR [rbx+0x8],ecx
(gdb) x/4xb 0x7438c8
0x7438c8:    0x28    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7176314cc     <Remove.Remove_Look…
  rbx 0x7438c0           7616704                r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x14               20                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff717633000     140699226025984        ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000000    0x00007ff7176314ab
0x5ffe30:    0x0000000000000028    0x000000000000000a
0x5ffe40:    0x7ffffffffffffffc    0x0000000000000001
0x5ffe50:    0x00007ff717637040    0x00007ff717631525
(gdb) x/4xb 0x7438c8
0x7438c8:    0x28    0x00    0x00    0x00
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds 7616704 (in hex `0x7438c0`). It calculates `rbx+0x8` and gets `0x7438c8`. `cmp` compares the memory at `[rbx+Node.number]`, which holds 40 (in hex `0x28`), with `ecx`, which holds 20 (in hex `0x14`). Secretly it subtracts: 40 − 20 = 20. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7176314c9` and is now `0x7ff7176314cc`. The instruction is 3 bytes long (`39 4b 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7438c8`: `28 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 40 (in hex `0x28`).

#### Step 107 of 164, line 117: `je .Remove_Cut`

*yes, take it out*

```text
(gdb) x/i $rip
=> 0x7ff7176314cc <Remove.Remove_Look+13>:    je     0x7ff7176314d3 <Remove.Remove_Cut>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7176314ce     <Remove.Remove_Look…
  rbx 0x7438c0           7616704                r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x14               20                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff717633000     140699226025984        ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000000    0x00007ff7176314ab
0x5ffe30:    0x0000000000000028    0x000000000000000a
0x5ffe40:    0x7ffffffffffffffc    0x0000000000000001
0x5ffe50:    0x00007ff717637040    0x00007ff717631525
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7176314cc` and is now `0x7ff7176314ce`. The instruction is 2 bytes long (`74 05`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 108 of 164, line 118: `lea r12, [rbx+Node.next]`

*go to the next address*

```text
(gdb) x/i $rip
=> 0x7ff7176314ce <Remove.Remove_Look+15>:    lea    r12,[rbx]
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7176314d1     <Remove.Remove_Look…
  rbx 0x7438c0           7616704                r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x14               20                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                    * r12 0x7438c0           7616704                ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000000    0x00007ff7176314ab
0x5ffe30:    0x0000000000000028    0x000000000000000a
0x5ffe40:    0x7ffffffffffffffc    0x0000000000000001
0x5ffe50:    0x00007ff717637040    0x00007ff717631525
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds 7616704 (in hex `0x7438c0`). The result 7616704 (in hex `0x7438c0`) goes into `r12`.
- **Registers:**  `r12` was `0x7ff717633000` and is now `0x7438c0`. `rip` was `0x7ff7176314ce` and is now `0x7ff7176314d1`. The instruction is 3 bytes long (`4c 8d 23`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 109 of 164, line 119: `jmp .Remove_Look`

*look again*

```text
(gdb) x/i $rip
=> 0x7ff7176314d1 <Remove.Remove_Look+18>:    jmp    0x7ff7176314bf <Remove.Remove_Look>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7176314bf     <Remove.Remove_Look>
  rbx 0x7438c0           7616704                r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x14               20                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x7438c0           7616704                ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000000    0x00007ff7176314ab
0x5ffe30:    0x0000000000000028    0x000000000000000a
0x5ffe40:    0x7ffffffffffffffc    0x0000000000000001
0x5ffe50:    0x00007ff717637040    0x00007ff717631525
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** This jump asks nothing. It always goes to `.Remove_Look`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7176314d1` and is now `0x7ff7176314bf`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 110 of 164, line 113: `mov rbx, [r12]`

*load address of the node*

```text
(gdb) x/i $rip
=> 0x7ff7176314bf <Remove.Remove_Look>:    mov    rbx,QWORD PTR [r12]
(gdb) x/8xb 0x7438c0
0x7438c0:    0x80    0x38    0x74    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7176314c3     <Remove.Remove_Look…
* rbx 0x743880           7616640                r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x14               20                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x7438c0           7616704                ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000000    0x00007ff7176314ab
0x5ffe30:    0x0000000000000028    0x000000000000000a
0x5ffe40:    0x7ffffffffffffffc    0x0000000000000001
0x5ffe50:    0x00007ff717637040    0x00007ff717631525
(gdb) x/8xb 0x7438c0
0x7438c0:    0x80    0x38    0x74    0x00    0x00    0x00    0x00    0x00
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `r12` holds 7616704 (in hex `0x7438c0`). That is the address: `0x7438c0`. It copies 8 bytes from the memory at `[r12]` into `rbx`. The number is 7616640 (in hex `0x743880`). Before, `rbx` held `0x7438c0`. That old number is gone now. The memory at `[r12]` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x7438c0` and is now `0x743880`. `rip` was `0x7ff7176314bf` and is now `0x7ff7176314c3`. The instruction is 4 bytes long (`49 8b 1c 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7438c0`: `80 38 74 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 7616640 (in hex `0x743880`).

#### Step 111 of 164, line 114: `cmp rbx, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff7176314c3 <Remove.Remove_Look+4>:    cmp    rbx,0x0
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7176314c7     <Remove.Remove_Look…
  rbx 0x743880           7616640                r9  0x1                1                    * eflags 0x202              [ IF ]
  rcx 0x14               20                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x7438c0           7616704                ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000000    0x00007ff7176314ab
0x5ffe30:    0x0000000000000028    0x000000000000000a
0x5ffe40:    0x7ffffffffffffffc    0x0000000000000001
0x5ffe50:    0x00007ff717637040    0x00007ff717631525
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `rbx`, which holds 7616640 (in hex `0x743880`), with the number `0`. Secretly it subtracts: 7616640 − 0 = 7616640. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7176314c3` and is now `0x7ff7176314c7`. The instruction is 4 bytes long (`48 83 fb 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 112 of 164, line 115: `je .Remove_Pop_Registers`

*yes, the number is not here*

```text
(gdb) x/i $rip
=> 0x7ff7176314c7 <Remove.Remove_Look+8>:    je     0x7ff7176314e2 <Remove.Remove_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7176314c9     <Remove.Remove_Look…
  rbx 0x743880           7616640                r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x14               20                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x7438c0           7616704                ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000000    0x00007ff7176314ab
0x5ffe30:    0x0000000000000028    0x000000000000000a
0x5ffe40:    0x7ffffffffffffffc    0x0000000000000001
0x5ffe50:    0x00007ff717637040    0x00007ff717631525
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7176314c7` and is now `0x7ff7176314c9`. The instruction is 2 bytes long (`74 19`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 113 of 164, line 116: `cmp [rbx+Node.number], ecx`

*is it the right one?*

```text
(gdb) x/i $rip
=> 0x7ff7176314c9 <Remove.Remove_Look+10>:    cmp    DWORD PTR [rbx+0x8],ecx
(gdb) x/4xb 0x743888
0x743888:    0x1e    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7176314cc     <Remove.Remove_Look…
  rbx 0x743880           7616640                r9  0x1                1                    * eflags 0x206              [ PF IF ]
  rcx 0x14               20                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x7438c0           7616704                ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000000    0x00007ff7176314ab
0x5ffe30:    0x0000000000000028    0x000000000000000a
0x5ffe40:    0x7ffffffffffffffc    0x0000000000000001
0x5ffe50:    0x00007ff717637040    0x00007ff717631525
(gdb) x/4xb 0x743888
0x743888:    0x1e    0x00    0x00    0x00
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds 7616640 (in hex `0x743880`). It calculates `rbx+0x8` and gets `0x743888`. `cmp` compares the memory at `[rbx+Node.number]`, which holds 30 (in hex `0x1e`), with `ecx`, which holds 20 (in hex `0x14`). Secretly it subtracts: 30 − 20 = 10. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7176314c9` and is now `0x7ff7176314cc`. The instruction is 3 bytes long (`39 4b 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x743888`: `1e 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 30 (in hex `0x1e`).

#### Step 114 of 164, line 117: `je .Remove_Cut`

*yes, take it out*

```text
(gdb) x/i $rip
=> 0x7ff7176314cc <Remove.Remove_Look+13>:    je     0x7ff7176314d3 <Remove.Remove_Cut>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7176314ce     <Remove.Remove_Look…
  rbx 0x743880           7616640                r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x14               20                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x7438c0           7616704                ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000000    0x00007ff7176314ab
0x5ffe30:    0x0000000000000028    0x000000000000000a
0x5ffe40:    0x7ffffffffffffffc    0x0000000000000001
0x5ffe50:    0x00007ff717637040    0x00007ff717631525
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7176314cc` and is now `0x7ff7176314ce`. The instruction is 2 bytes long (`74 05`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 115 of 164, line 118: `lea r12, [rbx+Node.next]`

*go to the next address*

```text
(gdb) x/i $rip
=> 0x7ff7176314ce <Remove.Remove_Look+15>:    lea    r12,[rbx]
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7176314d1     <Remove.Remove_Look…
  rbx 0x743880           7616640                r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x14               20                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                    * r12 0x743880           7616640                ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000000    0x00007ff7176314ab
0x5ffe30:    0x0000000000000028    0x000000000000000a
0x5ffe40:    0x7ffffffffffffffc    0x0000000000000001
0x5ffe50:    0x00007ff717637040    0x00007ff717631525
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds 7616640 (in hex `0x743880`). The result 7616640 (in hex `0x743880`) goes into `r12`.
- **Registers:**  `r12` was `0x7438c0` and is now `0x743880`. `rip` was `0x7ff7176314ce` and is now `0x7ff7176314d1`. The instruction is 3 bytes long (`4c 8d 23`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 116 of 164, line 119: `jmp .Remove_Look`

*look again*

```text
(gdb) x/i $rip
=> 0x7ff7176314d1 <Remove.Remove_Look+18>:    jmp    0x7ff7176314bf <Remove.Remove_Look>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7176314bf     <Remove.Remove_Look>
  rbx 0x743880           7616640                r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x14               20                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x743880           7616640                ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000000    0x00007ff7176314ab
0x5ffe30:    0x0000000000000028    0x000000000000000a
0x5ffe40:    0x7ffffffffffffffc    0x0000000000000001
0x5ffe50:    0x00007ff717637040    0x00007ff717631525
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** This jump asks nothing. It always goes to `.Remove_Look`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7176314d1` and is now `0x7ff7176314bf`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 117 of 164, line 113: `mov rbx, [r12]`

*load address of the node*

```text
(gdb) x/i $rip
=> 0x7ff7176314bf <Remove.Remove_Look>:    mov    rbx,QWORD PTR [r12]
(gdb) x/8xb 0x743880
0x743880:    0x40    0x38    0x74    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7176314c3     <Remove.Remove_Look…
* rbx 0x743840           7616576                r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x14               20                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x743880           7616640                ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000000    0x00007ff7176314ab
0x5ffe30:    0x0000000000000028    0x000000000000000a
0x5ffe40:    0x7ffffffffffffffc    0x0000000000000001
0x5ffe50:    0x00007ff717637040    0x00007ff717631525
(gdb) x/8xb 0x743880
0x743880:    0x40    0x38    0x74    0x00    0x00    0x00    0x00    0x00
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `r12` holds 7616640 (in hex `0x743880`). That is the address: `0x743880`. It copies 8 bytes from the memory at `[r12]` into `rbx`. The number is 7616576 (in hex `0x743840`). Before, `rbx` held `0x743880`. That old number is gone now. The memory at `[r12]` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x743880` and is now `0x743840`. `rip` was `0x7ff7176314bf` and is now `0x7ff7176314c3`. The instruction is 4 bytes long (`49 8b 1c 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x743880`: `40 38 74 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 7616576 (in hex `0x743840`).

#### Step 118 of 164, line 114: `cmp rbx, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff7176314c3 <Remove.Remove_Look+4>:    cmp    rbx,0x0
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7176314c7     <Remove.Remove_Look…
  rbx 0x743840           7616576                r9  0x1                1                    * eflags 0x202              [ IF ]
  rcx 0x14               20                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x743880           7616640                ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000000    0x00007ff7176314ab
0x5ffe30:    0x0000000000000028    0x000000000000000a
0x5ffe40:    0x7ffffffffffffffc    0x0000000000000001
0x5ffe50:    0x00007ff717637040    0x00007ff717631525
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `rbx`, which holds 7616576 (in hex `0x743840`), with the number `0`. Secretly it subtracts: 7616576 − 0 = 7616576. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7176314c3` and is now `0x7ff7176314c7`. The instruction is 4 bytes long (`48 83 fb 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 119 of 164, line 115: `je .Remove_Pop_Registers`

*yes, the number is not here*

```text
(gdb) x/i $rip
=> 0x7ff7176314c7 <Remove.Remove_Look+8>:    je     0x7ff7176314e2 <Remove.Remove_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7176314c9     <Remove.Remove_Look…
  rbx 0x743840           7616576                r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x14               20                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x743880           7616640                ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000000    0x00007ff7176314ab
0x5ffe30:    0x0000000000000028    0x000000000000000a
0x5ffe40:    0x7ffffffffffffffc    0x0000000000000001
0x5ffe50:    0x00007ff717637040    0x00007ff717631525
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7176314c7` and is now `0x7ff7176314c9`. The instruction is 2 bytes long (`74 19`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 120 of 164, line 116: `cmp [rbx+Node.number], ecx`

*is it the right one?*

```text
(gdb) x/i $rip
=> 0x7ff7176314c9 <Remove.Remove_Look+10>:    cmp    DWORD PTR [rbx+0x8],ecx
(gdb) x/4xb 0x743848
0x743848:    0x14    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7176314cc     <Remove.Remove_Look…
  rbx 0x743840           7616576                r9  0x1                1                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x14               20                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x743880           7616640                ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000000    0x00007ff7176314ab
0x5ffe30:    0x0000000000000028    0x000000000000000a
0x5ffe40:    0x7ffffffffffffffc    0x0000000000000001
0x5ffe50:    0x00007ff717637040    0x00007ff717631525
(gdb) x/4xb 0x743848
0x743848:    0x14    0x00    0x00    0x00
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds 7616576 (in hex `0x743840`). It calculates `rbx+0x8` and gets `0x743848`. `cmp` compares the memory at `[rbx+Node.number]`, which holds 20 (in hex `0x14`), with `ecx`, which holds 20 (in hex `0x14`). Secretly it subtracts: 20 − 20 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7176314c9` and is now `0x7ff7176314cc`. The instruction is 3 bytes long (`39 4b 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x743848`: `14 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 20 (in hex `0x14`).

#### Step 121 of 164, line 117: `je .Remove_Cut`

*yes, take it out*

```text
(gdb) x/i $rip
=> 0x7ff7176314cc <Remove.Remove_Look+13>:    je     0x7ff7176314d3 <Remove.Remove_Cut>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7176314d3     <Remove.Remove_Cut>
  rbx 0x743840           7616576                r9  0x1                1                      eflags 0x246              [ PF ZF IF ]
  rcx 0x14               20                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x743880           7616640                ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000000    0x00007ff7176314ab
0x5ffe30:    0x0000000000000028    0x000000000000000a
0x5ffe40:    0x7ffffffffffffffc    0x0000000000000001
0x5ffe50:    0x00007ff717637040    0x00007ff717631525
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Remove_Cut`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7176314cc` and is now `0x7ff7176314d3`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 122 of 164, line 121: `mov rax, [rbx+Node.next]`

*load what comes behind it*

```text
(gdb) x/i $rip
=> 0x7ff7176314d3 <Remove.Remove_Cut>:    mov    rax,QWORD PTR [rbx]
(gdb) x/8xb 0x743840
0x743840:    0x30    0xdf    0x73    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x73df30           7593776                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7176314d6     <Remove.Remove_Cut+…
  rbx 0x743840           7616576                r9  0x1                1                      eflags 0x246              [ PF ZF IF ]
  rcx 0x14               20                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x743880           7616640                ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000000    0x00007ff7176314ab
0x5ffe30:    0x0000000000000028    0x000000000000000a
0x5ffe40:    0x7ffffffffffffffc    0x0000000000000001
0x5ffe50:    0x00007ff717637040    0x00007ff717631525
(gdb) x/8xb 0x743840
0x743840:    0x30    0xdf    0x73    0x00    0x00    0x00    0x00    0x00
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds 7616576 (in hex `0x743840`). That is the address: `0x743840`. It copies 8 bytes from the memory at `[rbx+Node.next]` into `rax`. The number is 7593776 (in hex `0x73df30`). Before, `rax` held 10 (in hex `0xa`). That old number is gone now. The memory at `[rbx+Node.next]` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0xa` and is now `0x73df30`. `rip` was `0x7ff7176314d3` and is now `0x7ff7176314d6`. The instruction is 3 bytes long (`48 8b 03`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x743840`: `30 df 73 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 7593776 (in hex `0x73df30`).

#### Step 123 of 164, line 122: `mov [r12], rax`

*the chain goes on there*

```text
(gdb) x/i $rip
=> 0x7ff7176314d6 <Remove.Remove_Cut+3>:    mov    QWORD PTR [r12],rax
(gdb) x/8xb 0x743880
0x743880:    0x40    0x38    0x74    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x73df30           7593776                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7176314da     <Remove.Remove_Cut+…
  rbx 0x743840           7616576                r9  0x1                1                      eflags 0x246              [ PF ZF IF ]
  rcx 0x14               20                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x743880           7616640                ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000000    0x00007ff7176314ab
0x5ffe30:    0x0000000000000028    0x000000000000000a
0x5ffe40:    0x7ffffffffffffffc    0x0000000000000001
0x5ffe50:    0x00007ff717637040    0x00007ff717631525
(gdb) x/8xb 0x743880
0x743880:    0x30    0xdf    0x73    0x00    0x00    0x00    0x00    0x00
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `r12` holds 7616640 (in hex `0x743880`). That is the address: `0x743880`. It copies 8 bytes from `rax` into the memory at `[r12]`. The number is 7593776 (in hex `0x73df30`). Before, the memory at `[r12]` held `0x743840`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff7176314d6` and is now `0x7ff7176314da`. The instruction is 4 bytes long (`49 89 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x743880` were `40 38 74 00 00 00 00 00` and are now `30 df 73 00 00 00 00 00`. The lowest byte stands first. As a number that is 7593776 (in hex `0x73df30`).

#### Step 124 of 164, line 123: `mov rcx, rbx`

*load address of the node*

```text
(gdb) x/i $rip
=> 0x7ff7176314da <Remove.Remove_Cut+7>:    mov    rcx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x73df30           7593776                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7176314dd     <Remove.Remove_Cut+…
  rbx 0x743840           7616576                r9  0x1                1                      eflags 0x246              [ PF ZF IF ]
* rcx 0x743840           7616576                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x743880           7616640                ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000000    0x00007ff7176314ab
0x5ffe30:    0x0000000000000028    0x000000000000000a
0x5ffe40:    0x7ffffffffffffffc    0x0000000000000001
0x5ffe50:    0x00007ff717637040    0x00007ff717631525
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rcx`. The number is 7616576 (in hex `0x743840`). Before, `rcx` held 20 (in hex `0x14`). That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x14` and is now `0x743840`. `rip` was `0x7ff7176314da` and is now `0x7ff7176314dd`. The instruction is 3 bytes long (`48 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 125 of 164, line 124: `call free`

*give its room back*

```text
(gdb) x/i $rip
=> 0x7ff7176314dd <Remove.Remove_Cut+10>:    call   0x7ff7176328d0 <free>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7176314e2     <Remove.Remove_Pop_…
  rbx 0x743840           7616576              * r9  0x743840           7616576              * eflags 0x206              [ PF IF ]
* rcx 0x730000           7536640              * r10 0x730000           7536640                cs     0x33               51
  rdx 0x10000            65536                * r11 0x5ffcd0           6290640                ss     0x2b               43
  rsi 0x1                1                      r12 0x743880           7616640                ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000000    0x00007ff700000000
0x5ffe30:    0x0000000000000028    0x000000000000000a
0x5ffe40:    0x7ffffffffffffffc    0x0000000000000001
0x5ffe50:    0x00007ff717637040    0x00007ff717631525
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `free`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x73df30` and is now `0x1`. `rcx` was `0x743840` and is now `0x730000`. `r9` was `0x1` and is now `0x743840`. `r10` was `0x7ffd15fe9e80` and is now `0x730000`. `r11` was `0x5ffc80` and is now `0x5ffcd0`. `rip` was `0x7ff7176314dd` and is now `0x7ff7176314e2`. The instruction is 5 bytes long (`e8 ee 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 126 of 164, line 126: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7176314e2 <Remove.Remove_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7176314e6     <Remove.Remove_Pop_…
  rbx 0x743840           7616576                r9  0x743840           7616576                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640                r10 0x730000           7536640                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcd0           6290640                ss     0x2b               43
  rsi 0x1                1                      r12 0x743880           7616640                ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000001    0x00007ff717637040
0x5ffe58:    0x00007ff717631525    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff717637040    0x0000000000000001
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 + 40 = 6291016 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe48`. `rip` was `0x7ff7176314e2` and is now `0x7ff7176314e6`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 127 of 164, line 127: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7176314e6 <Remove.Remove_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7176314e8     <Remove.Remove_Pop_…
  rbx 0x743840           7616576                r9  0x743840           7616576                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640                r10 0x730000           7536640                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcd0           6290640                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff717637040    0x00007ff717631525
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff717637040
0x5ffe80:    0x0000000000000001    0x00007ff7176310c9
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe48` becomes `0x5ffe50`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `r12` was `0x743880` and is now `0x1`. `rip` was `0x7ff7176314e6` and is now `0x7ff7176314e8`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 128 of 164, line 128: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7176314e8 <Remove.Remove_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7176314e9     <Remove.Remove_Pop_…
* rbx 0x7ff717637040     140699226042432        r9  0x743840           7616576                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640                r10 0x730000           7536640                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcd0           6290640                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff717631525    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff717637040    0x0000000000000001
0x5ffe88:    0x00007ff7176310c9    0x00007ff700000002
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff717637040`. Then `rsp` becomes 8 larger: `0x5ffe50` becomes `0x5ffe58`.
- **Registers:**  `rbx` was `0x743840` and is now `0x7ff717637040`. `rsp` was `0x5ffe50` and is now `0x5ffe58`. `rip` was `0x7ff7176314e8` and is now `0x7ff7176314e9`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe50`. There stood `40 70 63 17 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 129 of 164, line 129: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7176314e9 <Remove.Remove_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631525     <main+59>
  rbx 0x7ff717637040     140699226042432        r9  0x743840           7616576                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640                r10 0x730000           7536640                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcd0           6290640                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff717637040
0x5ffe80:    0x0000000000000001    0x00007ff7176310c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff717631525`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff7176314e9` and is now `0x7ff717631525`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `25 15 63 17 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 130 of 164, line 153: `call Show_Chain`

*show it again*

```text
(gdb) x/i $rip
=> 0x7ff717631525 <main+59>:    call   0x7ff71763147b <Show_Chain.Show_Chain_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763147b     <Show_Chain.Show_Ch…
  rbx 0x7ff717637040     140699226042432        r9  0x743840           7616576                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640                r10 0x730000           7536640                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcd0           6290640                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff71763152a    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff717637040    0x0000000000000001
0x5ffe88:    0x00007ff7176310c9    0x00007ff700000002
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff71763152a`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Chain`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff717631525` and is now `0x7ff71763147b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `2a 15 63 17 f7 7f 00 00`. As a number that is `0x7ff71763152a`.

#### Step 131 of 164, line 79: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff71763147b <Show_Chain.Show_Chain_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763147c     <Show_Chain.Show_Ch…
  rbx 0x7ff717637040     140699226042432        r9  0x743840           7616576                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640                r10 0x730000           7536640                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcd0           6290640                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff717637040    0x00007ff71763152a
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff717637040
0x5ffe80:    0x0000000000000001    0x00007ff7176310c9
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe58` becomes `0x5ffe50`. Then the number `0x7ff717637040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe50`. `rip` was `0x7ff71763147b` and is now `0x7ff71763147c`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe50`, holds `40 70 63 17 f7 7f 00 00`. As a number that is `0x7ff717637040`.

#### Step 132 of 164, line 80: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff71763147c <Show_Chain.Show_Chain_Push_Registers+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631480     <Show_Chain.Show_Ch…
  rbx 0x7ff717637040     140699226042432        r9  0x743840           7616576                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640                r10 0x730000           7536640                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcd0           6290640                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x000000000000000a
0x5ffe40:    0x7ffffffffffffffc    0x0000000000000001
0x5ffe50:    0x00007ff717637040    0x00007ff71763152a
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 − 32 = 6290992 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe30`. `rip` was `0x7ff71763147c` and is now `0x7ff717631480`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 133 of 164, line 81: `mov rbx, [First]`

*begin with the first node*

```text
(gdb) x/i $rip
=> 0x7ff717631480 <Show_Chain.Show_Chain_Push_Registers+5>:    mov    rbx,QWORD PTR [rip+0x1b79]        # 0x7ff717633000 <__data_start__>
(gdb) x/8xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631487     <Show_Chain.Show_Ch…
* rbx 0x7438c0           7616704                r9  0x743840           7616576                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640                r10 0x730000           7536640                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcd0           6290640                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x000000000000000a
0x5ffe40:    0x7ffffffffffffffc    0x0000000000000001
0x5ffe50:    0x00007ff717637040    0x00007ff71763152a
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/8xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff717633000`. That is the place that we call `First`. It copies 8 bytes from the memory at `[First]` into `rbx`. The number is 7616704 (in hex `0x7438c0`). Before, `rbx` held `0x7ff717637040`. That old number is gone now. The memory at `[First]` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x7ff717637040` and is now `0x7438c0`. `rip` was `0x7ff717631480` and is now `0x7ff717631487`. The instruction is 7 bytes long (`48 8b 1d 79 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff717633000` (`First`): `c0 38 74 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 7616704 (in hex `0x7438c0`).

#### Step 134 of 164, line 83: `cmp rbx, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff717631487 <Show_Chain.Show_Chain_Next>:    cmp    rbx,0x0
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763148b     <Show_Chain.Show_Ch…
  rbx 0x7438c0           7616704                r9  0x743840           7616576                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640                r10 0x730000           7536640                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcd0           6290640                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x000000000000000a
0x5ffe40:    0x7ffffffffffffffc    0x0000000000000001
0x5ffe50:    0x00007ff717637040    0x00007ff71763152a
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `rbx`, which holds 7616704 (in hex `0x7438c0`), with the number `0`. Secretly it subtracts: 7616704 − 0 = 7616704. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff717631487` and is now `0x7ff71763148b`. The instruction is 4 bytes long (`48 83 fb 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 135 of 164, line 84: `je .Show_Chain_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff71763148b <Show_Chain.Show_Chain_Next+4>:    je     0x7ff7176314a1 <Show_Chain.Show_Chain_Done>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763148d     <Show_Chain.Show_Ch…
  rbx 0x7438c0           7616704                r9  0x743840           7616576                eflags 0x206              [ PF IF ]
  rcx 0x730000           7536640                r10 0x730000           7536640                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcd0           6290640                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x000000000000000a
0x5ffe40:    0x7ffffffffffffffc    0x0000000000000001
0x5ffe50:    0x00007ff717637040    0x00007ff71763152a
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff71763148b` and is now `0x7ff71763148d`. The instruction is 2 bytes long (`74 14`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 136 of 164, line 85: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff71763148d <Show_Chain.Show_Chain_Next+6>:    lea    rcx,[rip+0x1b74]        # 0x7ff717633008 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631494     <Show_Chain.Show_Ch…
  rbx 0x7438c0           7616704                r9  0x743840           7616576                eflags 0x206              [ PF IF ]
* rcx 0x7ff717633008     140699226025992        r10 0x730000           7536640                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcd0           6290640                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x000000000000000a
0x5ffe40:    0x7ffffffffffffffc    0x0000000000000001
0x5ffe50:    0x00007ff717637040    0x00007ff71763152a
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff717633008` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x730000` and is now `0x7ff717633008`. `rip` was `0x7ff71763148d` and is now `0x7ff717631494`. The instruction is 7 bytes long (`48 8d 0d 74 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 137 of 164, line 86: `mov edx, [rbx+Node.number]`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff717631494 <Show_Chain.Show_Chain_Next+13>:    mov    edx,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x7438c8
0x7438c8:    0x28    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631497     <Show_Chain.Show_Ch…
  rbx 0x7438c0           7616704                r9  0x743840           7616576                eflags 0x206              [ PF IF ]
  rcx 0x7ff717633008     140699226025992        r10 0x730000           7536640                cs     0x33               51
* rdx 0x28               40                     r11 0x5ffcd0           6290640                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x000000000000000a
0x5ffe40:    0x7ffffffffffffffc    0x0000000000000001
0x5ffe50:    0x00007ff717637040    0x00007ff71763152a
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/4xb 0x7438c8
0x7438c8:    0x28    0x00    0x00    0x00
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds 7616704 (in hex `0x7438c0`). It calculates `rbx+0x8` and gets `0x7438c8`. It copies 4 bytes from the memory at `[rbx+Node.number]` into `edx`. The number is 40 (in hex `0x28`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[rbx+Node.number]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x28`. `rip` was `0x7ff717631494` and is now `0x7ff717631497`. The instruction is 3 bytes long (`8b 53 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7438c8`: `28 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 40 (in hex `0x28`).

#### Step 138 of 164, line 87: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff717631497 <Show_Chain.Show_Chain_Next+16>:    call   0x7ff717632680 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763149c     <Show_Chain.Show_Ch…
  rbx 0x7438c0           7616704              * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffd80           6290816              * r10 0x5ffa4e           6289998                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x0000000000000028
0x5ffe40:    0x7ffffffffffffffc    0x0000000000743840
0x5ffe50:    0x00007ff717637040    0x00007ff71763152a
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x3`. `rcx` was `0x7ff717633008` and is now `0x5ffd80`. `rdx` was `0x28` and is now `0x10000`. `r9` was `0x743840` and is now `0x2042`. `r10` was `0x730000` and is now `0x5ffa4e`. `r11` was `0x5ffcd0` and is now `0x5ffc80`. `rip` was `0x7ff717631497` and is now `0x7ff71763149c`. The instruction is 5 bytes long (`e8 e4 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 139 of 164, line 88: `mov rbx, [rbx+Node.next]`

*go to the next node*

```text
(gdb) x/i $rip
=> 0x7ff71763149c <Show_Chain.Show_Chain_Next+21>:    mov    rbx,QWORD PTR [rbx]
(gdb) x/8xb 0x7438c0
0x7438c0:    0x80    0x38    0x74    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763149f     <Show_Chain.Show_Ch…
* rbx 0x743880           7616640                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x0000000000000028
0x5ffe40:    0x7ffffffffffffffc    0x0000000000743840
0x5ffe50:    0x00007ff717637040    0x00007ff71763152a
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/8xb 0x7438c0
0x7438c0:    0x80    0x38    0x74    0x00    0x00    0x00    0x00    0x00
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds 7616704 (in hex `0x7438c0`). That is the address: `0x7438c0`. It copies 8 bytes from the memory at `[rbx+Node.next]` into `rbx`. The number is 7616640 (in hex `0x743880`). Before, `rbx` held `0x7438c0`. That old number is gone now. The memory at `[rbx+Node.next]` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x7438c0` and is now `0x743880`. `rip` was `0x7ff71763149c` and is now `0x7ff71763149f`. The instruction is 3 bytes long (`48 8b 1b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7438c0`: `80 38 74 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 7616640 (in hex `0x743880`).

#### Step 140 of 164, line 89: `jmp .Show_Chain_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x7ff71763149f <Show_Chain.Show_Chain_Next+24>:    jmp    0x7ff717631487 <Show_Chain.Show_Chain_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631487     <Show_Chain.Show_Ch…
  rbx 0x743880           7616640                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x0000000000000028
0x5ffe40:    0x7ffffffffffffffc    0x0000000000743840
0x5ffe50:    0x00007ff717637040    0x00007ff71763152a
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** This jump asks nothing. It always goes to `.Show_Chain_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff71763149f` and is now `0x7ff717631487`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 141 of 164, line 83: `cmp rbx, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff717631487 <Show_Chain.Show_Chain_Next>:    cmp    rbx,0x0
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763148b     <Show_Chain.Show_Ch…
  rbx 0x743880           7616640                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x0000000000000028
0x5ffe40:    0x7ffffffffffffffc    0x0000000000743840
0x5ffe50:    0x00007ff717637040    0x00007ff71763152a
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `rbx`, which holds 7616640 (in hex `0x743880`), with the number `0`. Secretly it subtracts: 7616640 − 0 = 7616640. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff717631487` and is now `0x7ff71763148b`. The instruction is 4 bytes long (`48 83 fb 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 142 of 164, line 84: `je .Show_Chain_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff71763148b <Show_Chain.Show_Chain_Next+4>:    je     0x7ff7176314a1 <Show_Chain.Show_Chain_Done>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763148d     <Show_Chain.Show_Ch…
  rbx 0x743880           7616640                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x0000000000000028
0x5ffe40:    0x7ffffffffffffffc    0x0000000000743840
0x5ffe50:    0x00007ff717637040    0x00007ff71763152a
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff71763148b` and is now `0x7ff71763148d`. The instruction is 2 bytes long (`74 14`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 143 of 164, line 85: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff71763148d <Show_Chain.Show_Chain_Next+6>:    lea    rcx,[rip+0x1b74]        # 0x7ff717633008 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631494     <Show_Chain.Show_Ch…
  rbx 0x743880           7616640                r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff717633008     140699226025992        r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x0000000000000028
0x5ffe40:    0x7ffffffffffffffc    0x0000000000743840
0x5ffe50:    0x00007ff717637040    0x00007ff71763152a
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff717633008` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffd80` and is now `0x7ff717633008`. `rip` was `0x7ff71763148d` and is now `0x7ff717631494`. The instruction is 7 bytes long (`48 8d 0d 74 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 144 of 164, line 86: `mov edx, [rbx+Node.number]`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff717631494 <Show_Chain.Show_Chain_Next+13>:    mov    edx,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x743888
0x743888:    0x1e    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631497     <Show_Chain.Show_Ch…
  rbx 0x743880           7616640                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff717633008     140699226025992        r10 0x5ffa4e           6289998                cs     0x33               51
* rdx 0x1e               30                     r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x0000000000000028
0x5ffe40:    0x7ffffffffffffffc    0x0000000000743840
0x5ffe50:    0x00007ff717637040    0x00007ff71763152a
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/4xb 0x743888
0x743888:    0x1e    0x00    0x00    0x00
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds 7616640 (in hex `0x743880`). It calculates `rbx+0x8` and gets `0x743888`. It copies 4 bytes from the memory at `[rbx+Node.number]` into `edx`. The number is 30 (in hex `0x1e`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[rbx+Node.number]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x1e`. `rip` was `0x7ff717631494` and is now `0x7ff717631497`. The instruction is 3 bytes long (`8b 53 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x743888`: `1e 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 30 (in hex `0x1e`).

#### Step 145 of 164, line 87: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff717631497 <Show_Chain.Show_Chain_Next+16>:    call   0x7ff717632680 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763149c     <Show_Chain.Show_Ch…
  rbx 0x743880           7616640                r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x000000000000001e
0x5ffe40:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe50:    0x00007ff717637040    0x00007ff71763152a
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff717633008` and is now `0x5ffd80`. `rdx` was `0x1e` and is now `0x10000`. `rip` was `0x7ff717631497` and is now `0x7ff71763149c`. The instruction is 5 bytes long (`e8 e4 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 146 of 164, line 88: `mov rbx, [rbx+Node.next]`

*go to the next node*

```text
(gdb) x/i $rip
=> 0x7ff71763149c <Show_Chain.Show_Chain_Next+21>:    mov    rbx,QWORD PTR [rbx]
(gdb) x/8xb 0x743880
0x743880:    0x30    0xdf    0x73    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763149f     <Show_Chain.Show_Ch…
* rbx 0x73df30           7593776                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x000000000000001e
0x5ffe40:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe50:    0x00007ff717637040    0x00007ff71763152a
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/8xb 0x743880
0x743880:    0x30    0xdf    0x73    0x00    0x00    0x00    0x00    0x00
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds 7616640 (in hex `0x743880`). That is the address: `0x743880`. It copies 8 bytes from the memory at `[rbx+Node.next]` into `rbx`. The number is 7593776 (in hex `0x73df30`). Before, `rbx` held `0x743880`. That old number is gone now. The memory at `[rbx+Node.next]` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x743880` and is now `0x73df30`. `rip` was `0x7ff71763149c` and is now `0x7ff71763149f`. The instruction is 3 bytes long (`48 8b 1b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x743880`: `30 df 73 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 7593776 (in hex `0x73df30`).

#### Step 147 of 164, line 89: `jmp .Show_Chain_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x7ff71763149f <Show_Chain.Show_Chain_Next+24>:    jmp    0x7ff717631487 <Show_Chain.Show_Chain_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631487     <Show_Chain.Show_Ch…
  rbx 0x73df30           7593776                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x000000000000001e
0x5ffe40:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe50:    0x00007ff717637040    0x00007ff71763152a
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** This jump asks nothing. It always goes to `.Show_Chain_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff71763149f` and is now `0x7ff717631487`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 148 of 164, line 83: `cmp rbx, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff717631487 <Show_Chain.Show_Chain_Next>:    cmp    rbx,0x0
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763148b     <Show_Chain.Show_Ch…
  rbx 0x73df30           7593776                r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x000000000000001e
0x5ffe40:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe50:    0x00007ff717637040    0x00007ff71763152a
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `rbx`, which holds 7593776 (in hex `0x73df30`), with the number `0`. Secretly it subtracts: 7593776 − 0 = 7593776. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff717631487` and is now `0x7ff71763148b`. The instruction is 4 bytes long (`48 83 fb 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 149 of 164, line 84: `je .Show_Chain_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff71763148b <Show_Chain.Show_Chain_Next+4>:    je     0x7ff7176314a1 <Show_Chain.Show_Chain_Done>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71763148d     <Show_Chain.Show_Ch…
  rbx 0x73df30           7593776                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x000000000000001e
0x5ffe40:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe50:    0x00007ff717637040    0x00007ff71763152a
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff71763148b` and is now `0x7ff71763148d`. The instruction is 2 bytes long (`74 14`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 150 of 164, line 85: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff71763148d <Show_Chain.Show_Chain_Next+6>:    lea    rcx,[rip+0x1b74]        # 0x7ff717633008 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff717631494     <Show_Chain.Show_Ch…
  rbx 0x73df30           7593776                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x7ff717633008     140699226025992        r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff717637048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000000028    0x000000000000001e
0x5ffe40:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe50:    0x00007ff717637040    0x00007ff71763152a
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/12xb 0x7ff717633000
0x7ff717633000 <__data_start__>:    0xc0    0x38    0x74    0x00    0x00    0x00    0x00    0x00
0x7ff717633008 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff717633008` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffd80` and is now `0x7ff717633008`. `rip` was `0x7ff71763148d` and is now `0x7ff717631494`. The instruction is 7 bytes long (`48 8d 0d 74 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

---

## `tree.asm`: the source code

```nasm
;
; FILE: tree.asm
;
; DESCRIPTION:
; A tree that keeps its numbers in order.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern malloc                                                   ; gives room on the heap
extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

struc Node                                                      ; one part of the tree
.left:
  resq      1                                                   ; address of the smaller side, or 0
.right:
  resq      1                                                   ; address of the larger side, or 0
.number:
  resd      1                                                   ; what it holds
  alignb    8                                                   ; 4 empty bytes
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Root:
  dq        0                                                   ; address of the top node, or 0
Form:
  db        "%d ", 0                                            ; one number
Numbers:
  dd        50, 30, 80, 20, 40, 90, 70                          ; seven numbers
Text:
  db        "found %d after %d questions", 10, 0                ; line for a search

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Puts a number into the tree.
;
; @details r12 is the address of the place where the next address stands.
;
; @param   ecx  the number
; @retval  None
;
Add_Node:
.Add_Node_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ebx, ecx                                            ; keep the number
  lea       r12, [Root]                                         ; begin at the root
.Add_Node_Look:
  mov       rax, [r12]                                          ; load address of the node
  cmp       rax, 0                                              ; is this place free?
  je        .Add_Node_Make                                      ; yes, the number belongs here
  lea       r12, [rax+Node.left]                                ; expect the smaller side
  cmp       ebx, [rax+Node.number]                              ; compare both numbers
  jl        .Add_Node_Look                                      ; it is smaller, go there
  lea       r12, [rax+Node.right]                               ; take the larger side
  jmp       .Add_Node_Look                                      ; look again
.Add_Node_Make:
  mov       ecx, Node_size                                      ; load the size of one node
  call      malloc                                              ; ask for a room
  mov       qword [rax+Node.left], 0                            ; nothing on the smaller side
  mov       qword [rax+Node.right], 0                           ; nothing on the larger side
  mov       [rax+Node.number], ebx                              ; store the number
  mov       [r12], rax                                          ; hang it into the tree
.Add_Node_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Shows a tree from the smallest to the largest number.
;
; @details First the left side, then the node, then the right side.
;
; @param   rcx  address of the node, or 0
; @retval  None
;
Show_Tree:
.Show_Tree_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the address
  cmp       rbx, 0                                              ; is there nothing?
  je        .Show_Tree_Pop_Registers                            ; then there is nothing to do
  mov       rcx, [rbx+Node.left]                                ; load the smaller side
  call      Show_Tree                                           ; show all of it
  lea       rcx, [Form]                                         ; load address of the line
  mov       edx, [rbx+Node.number]                              ; load the number
  call      printf                                              ; show it
  mov       rcx, [rbx+Node.right]                               ; load the larger side
  call      Show_Tree                                           ; show all of it
.Show_Tree_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Searches a number in the tree.
;
; @details Every question throws one side away.
;
; @param   ecx  the number
; @retval  eax  1 if it is there, r10d  how many questions
;
Find_Node:
.Find_Node_Start:
  mov       r11, [Root]                                         ; begin at the root
  xor       r10d, r10d                                          ; no question yet
  xor       eax, eax                                            ; expect that it is not there
.Find_Node_Look:
  cmp       r11, 0                                              ; is this the end?
  je        .Find_Node_Done                                     ; yes, it is not there
  inc       r10d                                                ; count the question
  cmp       ecx, [r11+Node.number]                              ; compare both numbers
  je        .Find_Node_Yes                                      ; found
  jl        .Find_Node_Left                                     ; it must be on the smaller side
  mov       r11, [r11+Node.right]                               ; go to the larger side
  jmp       .Find_Node_Look                                     ; look again
.Find_Node_Left:
  mov       r11, [r11+Node.left]                                ; go to the smaller side
  jmp       .Find_Node_Look                                     ; look again
.Find_Node_Yes:
  mov       eax, 1                                              ; it is there
.Find_Node_Done:
  ret                                                           ; return to caller

;
; @brief   Builds a tree, shows it and searches 40.
;
; @details The numbers come in without any order.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  xor       ebx, ebx                                            ; begin with number 0
.main_Next:
  lea       rax, [Numbers]                                      ; load address of the list
  mov       ecx, [rax+rbx*4]                                    ; load one number
  call      Add_Node                                            ; put it into the tree
  inc       ebx                                                 ; go to the next one
  cmp       ebx, 7                                              ; compare with the count
  jl        .main_Next                                          ; repeat for all
.main_Show:
  mov       rcx, [Root]                                         ; load address of the top
  call      Show_Tree                                           ; show everything
  mov       ecx, 10                                             ; load the letter
  call      putchar                                             ; end the line
  mov       ecx, 40                                             ; load the number
  call      Find_Node                                           ; search it
  mov       edx, eax                                            ; load the answer
  mov       r8d, r10d                                           ; load the questions
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                                  | **What it does**                                             |
| -------- | ----------------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                             | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern malloc`                           | `malloc` is not in this file. The linker finds it in a library. |
| 15       | `extern printf`                           | `printf` is not in this file. The linker finds it in a library. |
| 16       | `extern putchar`                          | `putchar` is not in this file. The linker finds it in a library. |
| 18       | `global main`                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 20       | `struc Node`                              | It begins the plan of a thing with several fields, called `Node`. It makes no bytes. NASM only counts the distances of the fields. |
| 21       | `.left:`                                  | A name for this place inside the data.                       |
| 22       | `resq 1`                                  | It reserves room in memory: 8 bytes. It is 0 when the program starts. |
| 23       | `.right:`                                 | A name for this place inside the data.                       |
| 24       | `resq 1`                                  | It reserves room in memory: 8 bytes. It is 0 when the program starts. |
| 25       | `.number:`                                | A name for this place inside the data.                       |
| 26       | `resd 1`                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 27       | `alignb 8`                                | It leaves bytes empty until the address is divisible by 8.   |
| 28       | `endstruc`                                | The plan ends here. NASM now also knows `Node_size`, the number of bytes of one whole thing. |
| 34       | `section .data`                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 35       | `Root:`                                   | A name for the memory that follows. In the code, `Root` is the address of its first byte, and `[Root]` is what lies there. |
| 36       | `dq 0`                                    | It writes a number into memory. `dq` means 8 bytes for each number. |
| 37       | `Form:`                                   | A name for the memory that follows. In the code, `Form` is the address of its first byte, and `[Form]` is what lies there. |
| 38       | `db "%d ", 0`                             | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 39       | `Numbers:`                                | A name for the memory that follows. In the code, `Numbers` is the address of its first byte, and `[Numbers]` is what lies there. |
| 40       | `dd 50, 30, 80, 20, 40, 90, 70`           | It writes 7 numbers into memory. `dd` means 4 bytes for each number. |
| 41       | `Text:`                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 42       | `db "found %d after %d questions", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 48       | `section .text`                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 58       | `Add_Node:`                               | The function `Add_Node` begins here. What it does: Puts a number into the tree. |
| 59       | `.Add_Node_Push_Registers:`               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Add_Node_Push_Registers`. |
| 60       | `push rbx`                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 61       | `push r12`                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 62       | `sub rsp, 40`                             | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 63       | `mov ebx, ecx`                            | It copies the number in `ecx` into `ebx`. `ecx` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 64       | `lea r12, [Root]`                         | It works out the address of `Root` and puts this address into `r12`. It only calculates: it does not read the memory. No flag changes. |
| 65       | `.Add_Node_Look:`                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Add_Node_Look`. |
| 66       | `mov rax, [r12]`                          | It goes to the memory at the address in `r12`, reads 8 bytes and copies them into `rax`. The memory keeps its number. The old number in `rax` is gone. No flag changes. |
| 67       | `cmp rax, 0`                              | It compares the number in `rax` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 68       | `je .Add_Node_Make`                       | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Add_Node_Make`. If no, it simply goes on with the next line. |
| 69       | `lea r12, [rax+Node.left]`                | It works out the address in `rax` plus the distance of the field `Node.left` and puts this address into `r12`. It only calculates: it does not read the memory. No flag changes. |
| 70       | `cmp ebx, [rax+Node.number]`              | It compares the number in `ebx` (4 bytes) with the number in memory at the address in `rax` plus the distance of the field `Node.number`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 71       | `jl .Add_Node_Look`                       | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.Add_Node_Look`. If no, it simply goes on with the next line. |
| 72       | `lea r12, [rax+Node.right]`               | It works out the address in `rax` plus the distance of the field `Node.right` and puts this address into `r12`. It only calculates: it does not read the memory. No flag changes. |
| 73       | `jmp .Add_Node_Look`                      | It jumps to `.Add_Node_Look`, always, without a question. The program goes on there. No flag changes. |
| 74       | `.Add_Node_Make:`                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Add_Node_Make`. |
| 75       | `mov ecx, Node_size`                      | It puts the number `Node_size` (the bytes of one whole `Node`) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 76       | `call malloc`                             | It calls the function `malloc`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `malloc`. When `malloc` is done, its `ret` comes back to the next line. What `malloc` does: gives room on the heap. |
| 77       | `mov qword [rax+Node.left], 0`            | It copies the number 0 into the memory at the address in `rax` plus the distance of the field `Node.left` (8 bytes). The old number there is gone. No flag changes. |
| 78       | `mov qword [rax+Node.right], 0`           | It copies the number 0 into the memory at the address in `rax` plus the distance of the field `Node.right` (8 bytes). The old number there is gone. No flag changes. |
| 79       | `mov [rax+Node.number], ebx`              | It copies the number in `ebx` into the memory at the address in `rax` plus the distance of the field `Node.number` (4 bytes). The old number there is gone. No flag changes. |
| 80       | `mov [r12], rax`                          | It copies the number in `rax` into the memory at the address in `r12` (8 bytes). The old number there is gone. No flag changes. |
| 81       | `.Add_Node_Pop_Registers:`                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Add_Node_Pop_Registers`. |
| 82       | `add rsp, 40`                             | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 83       | `pop r12`                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 84       | `pop rbx`                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 85       | `ret`                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 95       | `Show_Tree:`                              | The function `Show_Tree` begins here. What it does: Shows a tree from the smallest to the largest number. |
| 96       | `.Show_Tree_Push_Registers:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Tree_Push_Registers`. |
| 97       | `push rbx`                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 98       | `sub rsp, 32`                             | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 99       | `mov rbx, rcx`                            | It copies the number in `rcx` into `rbx`. `rcx` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 100      | `cmp rbx, 0`                              | It compares the number in `rbx` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 101      | `je .Show_Tree_Pop_Registers`             | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Show_Tree_Pop_Registers`. If no, it simply goes on with the next line. |
| 102      | `mov rcx, [rbx+Node.left]`                | It goes to the memory at the address in `rbx` plus the distance of the field `Node.left`, reads 8 bytes and copies them into `rcx`. The memory keeps its number. The old number in `rcx` is gone. No flag changes. |
| 103      | `call Show_Tree`                          | It calls the function `Show_Tree`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Tree`. When `Show_Tree` is done, its `ret` comes back to the next line. What `Show_Tree` does: Shows a tree from the smallest to the largest number. |
| 104      | `lea rcx, [Form]`                         | It works out the address of `Form` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 105      | `mov edx, [rbx+Node.number]`              | It goes to the memory at the address in `rbx` plus the distance of the field `Node.number`, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 106      | `call printf`                             | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 107      | `mov rcx, [rbx+Node.right]`               | It goes to the memory at the address in `rbx` plus the distance of the field `Node.right`, reads 8 bytes and copies them into `rcx`. The memory keeps its number. The old number in `rcx` is gone. No flag changes. |
| 108      | `call Show_Tree`                          | It calls the function `Show_Tree`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Tree`. When `Show_Tree` is done, its `ret` comes back to the next line. What `Show_Tree` does: Shows a tree from the smallest to the largest number. |
| 109      | `.Show_Tree_Pop_Registers:`               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Tree_Pop_Registers`. |
| 110      | `add rsp, 32`                             | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 111      | `pop rbx`                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 112      | `ret`                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 122      | `Find_Node:`                              | The function `Find_Node` begins here. What it does: Searches a number in the tree. |
| 123      | `.Find_Node_Start:`                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Find_Node_Start`. |
| 124      | `mov r11, [Root]`                         | It goes to the memory at the place that is called `Root`, reads 8 bytes and copies them into `r11`. The memory keeps its number. The old number in `r11` is gone. No flag changes. |
| 125      | `xor r10d, r10d`                          | It compares `r10d` with itself, bit by bit. Equal bits give 0, so `r10d` becomes 0. This is the short way to write 0 into a register. Writing to `r10d` sets the upper half of `r10` to 0. ZF becomes 1. |
| 126      | `xor eax, eax`                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 127      | `.Find_Node_Look:`                        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Find_Node_Look`. |
| 128      | `cmp r11, 0`                              | It compares the number in `r11` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 129      | `je .Find_Node_Done`                      | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Find_Node_Done`. If no, it simply goes on with the next line. |
| 130      | `inc r10d`                                | It adds 1 to `r10d` (4 bytes). Writing to `r10d` sets the upper half of `r10` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 131      | `cmp ecx, [r11+Node.number]`              | It compares the number in `ecx` (4 bytes) with the number in memory at the address in `r11` plus the distance of the field `Node.number`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 132      | `je .Find_Node_Yes`                       | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Find_Node_Yes`. If no, it simply goes on with the next line. |
| 133      | `jl .Find_Node_Left`                      | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.Find_Node_Left`. If no, it simply goes on with the next line. |
| 134      | `mov r11, [r11+Node.right]`               | It goes to the memory at the address in `r11` plus the distance of the field `Node.right`, reads 8 bytes and copies them into `r11`. The memory keeps its number. The old number in `r11` is gone. No flag changes. |
| 135      | `jmp .Find_Node_Look`                     | It jumps to `.Find_Node_Look`, always, without a question. The program goes on there. No flag changes. |
| 136      | `.Find_Node_Left:`                        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Find_Node_Left`. |
| 137      | `mov r11, [r11+Node.left]`                | It goes to the memory at the address in `r11` plus the distance of the field `Node.left`, reads 8 bytes and copies them into `r11`. The memory keeps its number. The old number in `r11` is gone. No flag changes. |
| 138      | `jmp .Find_Node_Look`                     | It jumps to `.Find_Node_Look`, always, without a question. The program goes on there. No flag changes. |
| 139      | `.Find_Node_Yes:`                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Find_Node_Yes`. |
| 140      | `mov eax, 1`                              | It puts the number 1 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 141      | `.Find_Node_Done:`                        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Find_Node_Done`. |
| 142      | `ret`                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 152      | `main:`                                   | The function `main` begins here. What it does: Builds a tree, shows it and searches 40. |
| 153      | `.main_Push_Registers:`                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 154      | `push rbx`                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 155      | `sub rsp, 32`                             | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 156      | `xor ebx, ebx`                            | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 157      | `.main_Next:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 158      | `lea rax, [Numbers]`                      | It works out the address of `Numbers` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 159      | `mov ecx, [rax+rbx*4]`                    | It goes to the memory at the address in `rax` plus `rbx` times 4, reads 4 bytes and copies them into `ecx`. The memory keeps its number. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 160      | `call Add_Node`                           | It calls the function `Add_Node`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Node`. When `Add_Node` is done, its `ret` comes back to the next line. What `Add_Node` does: Puts a number into the tree. |
| 161      | `inc ebx`                                 | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 162      | `cmp ebx, 7`                              | It compares the number in `ebx` (4 bytes) with the number 7. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 163      | `jl .main_Next`                           | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 164      | `.main_Show:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 165      | `mov rcx, [Root]`                         | It goes to the memory at the place that is called `Root`, reads 8 bytes and copies them into `rcx`. The memory keeps its number. The old number in `rcx` is gone. No flag changes. |
| 166      | `call Show_Tree`                          | It calls the function `Show_Tree`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Tree`. When `Show_Tree` is done, its `ret` comes back to the next line. What `Show_Tree` does: Shows a tree from the smallest to the largest number. |
| 167      | `mov ecx, 10`                             | It puts the number 10 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 168      | `call putchar`                            | It calls the function `putchar`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `putchar`. When `putchar` is done, its `ret` comes back to the next line. What `putchar` does: writes one letter on the screen. |
| 169      | `mov ecx, 40`                             | It puts the number 40 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 170      | `call Find_Node`                          | It calls the function `Find_Node`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Find_Node`. When `Find_Node` is done, its `ret` comes back to the next line. What `Find_Node` does: Searches a number in the tree. |
| 171      | `mov edx, eax`                            | It copies the number in `eax` into `edx`. `eax` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 172      | `mov r8d, r10d`                           | It copies the number in `r10d` into `r8d`. `r10d` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 173      | `lea rcx, [Text]`                         | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 174      | `call printf`                             | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 175      | `.main_Pop_Registers:`                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 176      | `xor eax, eax`                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 177      | `add rsp, 32`                             | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 178      | `pop rbx`                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 179      | `ret`                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `tree` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK055
PS> nasm -f win64 tree.asm
PS> gcc tree.obj -o tree.exe
PS> gdb -q .\tree.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff64eaa1502 in main ()
(gdb) x/i $rip
=> 0x7ff64eaa1502 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 55 tree
```

#### Step 1 of 450, line 154: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1502 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff64eaa7170     140695858475376        r8  0x7d71e0           8221152              * rip    0x7ff64eaa1503     <main+1>
  rbx 0x7ff64eaa7040     140695858475072        r9  0x7d3708           8206088                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x4384ae56ecda     74237139676378         cs     0x33               51
  rdx 0x7cded0           8183504                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff64eaa7040    0x00007ff64eaa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff64eaa1560
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff64eaa7040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff64eaa1502` and is now `0x7ff64eaa1503`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 aa 4e f6 7f 00 00`. As a number that is `0x7ff64eaa7040`.

#### Step 2 of 450, line 155: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1503 <main+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff64eaa7170     140695858475376        r8  0x7d71e0           8221152              * rip    0x7ff64eaa1507     <main+5>
  rbx 0x7ff64eaa7040     140695858475072        r9  0x7d3708           8206088                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x4384ae56ecda     74237139676378         cs     0x33               51
  rdx 0x7cded0           8183504                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64eaa7040
0x5ffe80:    0x00007ff64eaa7040    0x00007ff64eaa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `rsp` held 6291072 (in hex `0x5ffe80`). The processor calculates 6291072 − 32 = 6291040 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe60`. `rip` was `0x7ff64eaa1503` and is now `0x7ff64eaa1507`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 3 of 450, line 156: `xor ebx, ebx`

*begin with number 0*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1507 <main+5>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ff64eaa7170     140695858475376        r8  0x7d71e0           8221152              * rip    0x7ff64eaa1509     <main.main_Next>
* rbx 0x0                0                      r9  0x7d3708           8206088              * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x4384ae56ecda     74237139676378         cs     0x33               51
  rdx 0x7cded0           8183504                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64eaa7040
0x5ffe80:    0x00007ff64eaa7040    0x00007ff64eaa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held `0x4eaa7040`.
- **Registers:**  `rbx` was `0x7ff64eaa7040` and is now `0x0`. `rip` was `0x7ff64eaa1507` and is now `0x7ff64eaa1509`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 450, line 158: `lea rax, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1509 <main.main_Next>:    lea    rax,[rip+0x1afc]        # 0x7ff64eaa300c <Numbers>
(gdb) stepi
(gdb) info registers
* rax 0x7ff64eaa300c     140695858458636        r8  0x7d71e0           8221152              * rip    0x7ff64eaa1510     <main.main_Next+7>
  rbx 0x0                0                      r9  0x7d3708           8206088                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x4384ae56ecda     74237139676378         cs     0x33               51
  rdx 0x7cded0           8183504                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64eaa7040
0x5ffe80:    0x00007ff64eaa7040    0x00007ff64eaa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff64eaa300c` goes into `rax`. This is the address of `Numbers`.
- **Registers:**  `rax` was `0x7ff64eaa7170` and is now `0x7ff64eaa300c`. `rip` was `0x7ff64eaa1509` and is now `0x7ff64eaa1510`. The instruction is 7 bytes long (`48 8d 05 fc 1a 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 450, line 159: `mov ecx, [rax+rbx*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1510 <main.main_Next+7>:    mov    ecx,DWORD PTR [rax+rbx*4]
(gdb) x/4xb 0x7ff64eaa300c
0x7ff64eaa300c <Numbers>:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff64eaa300c     140695858458636        r8  0x7d71e0           8221152              * rip    0x7ff64eaa1513     <main.main_Next+10>
  rbx 0x0                0                      r9  0x7d3708           8206088                eflags 0x246              [ PF ZF IF ]
* rcx 0x32               50                     r10 0x4384ae56ecda     74237139676378         cs     0x33               51
  rdx 0x7cded0           8183504                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64eaa7040
0x5ffe80:    0x00007ff64eaa7040    0x00007ff64eaa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff64eaa300c
0x7ff64eaa300c <Numbers>:    0x32    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff64eaa300c` and `rbx` holds `0`. It calculates `rax+rbx*4` and gets `0x7ff64eaa300c`. That is the place that we call `Numbers`. It copies 4 bytes from the memory at `[rax+rbx*4]` into `ecx`. The number is 50 (in hex `0x32`). Before, `ecx` held `1`. That old number is gone now. The memory at `[rax+rbx*4]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x32`. `rip` was `0x7ff64eaa1510` and is now `0x7ff64eaa1513`. The instruction is 3 bytes long (`8b 0c 98`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff64eaa300c` (`Numbers`): `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 6 of 450, line 160: `call Add_Node`

*put it into the tree*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1513 <main.main_Next+10>:    call   0x7ff64eaa1450 <Add_Node.Add_Node_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff64eaa300c     140695858458636        r8  0x7d71e0           8221152              * rip    0x7ff64eaa1450     <Add_Node.Add_Node_…
  rbx 0x0                0                      r9  0x7d3708           8206088                eflags 0x246              [ PF ZF IF ]
  rcx 0x32               50                     r10 0x4384ae56ecda     74237139676378         cs     0x33               51
  rdx 0x7cded0           8183504                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff64eaa1518    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff64eaa7040    0x00007ff64eaa7040
0x5ffe88:    0x00007ff64eaa10c9    0x00007ff600000002
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff64eaa1518`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Add_Node`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff64eaa1513` and is now `0x7ff64eaa1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `18 15 aa 4e f6 7f 00 00`. As a number that is `0x7ff64eaa1518`.

#### Step 7 of 450, line 60: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1450 <Add_Node.Add_Node_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff64eaa300c     140695858458636        r8  0x7d71e0           8221152              * rip    0x7ff64eaa1451     <Add_Node.Add_Node_…
  rbx 0x0                0                      r9  0x7d3708           8206088                eflags 0x246              [ PF ZF IF ]
  rcx 0x32               50                     r10 0x4384ae56ecda     74237139676378         cs     0x33               51
  rdx 0x7cded0           8183504                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x0000000000000000    0x00007ff64eaa1518
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64eaa7040
0x5ffe80:    0x00007ff64eaa7040    0x00007ff64eaa10c9
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe58` becomes `0x5ffe50`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe50`. `rip` was `0x7ff64eaa1450` and is now `0x7ff64eaa1451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe50`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 8 of 450, line 61: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1451 <Add_Node.Add_Node_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff64eaa300c     140695858458636        r8  0x7d71e0           8221152              * rip    0x7ff64eaa1453     <Add_Node.Add_Node_…
  rbx 0x0                0                      r9  0x7d3708           8206088                eflags 0x246              [ PF ZF IF ]
  rcx 0x32               50                     r10 0x4384ae56ecda     74237139676378         cs     0x33               51
  rdx 0x7cded0           8183504                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000001    0x0000000000000000
0x5ffe58:    0x00007ff64eaa1518    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff64eaa7040    0x00007ff64eaa7040
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe50` becomes `0x5ffe48`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff64eaa1451` and is now `0x7ff64eaa1453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 9 of 450, line 62: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1453 <Add_Node.Add_Node_Push_Registers+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff64eaa300c     140695858458636        r8  0x7d71e0           8221152              * rip    0x7ff64eaa1457     <Add_Node.Add_Node_…
  rbx 0x0                0                      r9  0x7d3708           8206088              * eflags 0x202              [ IF ]
  rcx 0x32               50                     r10 0x4384ae56ecda     74237139676378         cs     0x33               51
  rdx 0x7cded0           8183504                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000000    0x00007ff64eaa1518
```

- **What:** `rsp` held 6291016 (in hex `0x5ffe48`). The processor calculates 6291016 − 40 = 6290976 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe20`. `rip` was `0x7ff64eaa1453` and is now `0x7ff64eaa1457`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 10 of 450, line 63: `mov ebx, ecx`

*keep the number*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1457 <Add_Node.Add_Node_Push_Registers+7>:    mov    ebx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff64eaa300c     140695858458636        r8  0x7d71e0           8221152              * rip    0x7ff64eaa1459     <Add_Node.Add_Node_…
* rbx 0x32               50                     r9  0x7d3708           8206088                eflags 0x202              [ IF ]
  rcx 0x32               50                     r10 0x4384ae56ecda     74237139676378         cs     0x33               51
  rdx 0x7cded0           8183504                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000000    0x00007ff64eaa1518
```

- **What:** It copies 4 bytes from `ecx` into `ebx`. The number is 50 (in hex `0x32`). Before, `ebx` held `0`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x0` and is now `0x32`. `rip` was `0x7ff64eaa1457` and is now `0x7ff64eaa1459`. The instruction is 2 bytes long (`89 cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 450, line 64: `lea r12, [Root]`

*begin at the root*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1459 <Add_Node.Add_Node_Push_Registers+9>:    lea    r12,[rip+0x1ba0]        # 0x7ff64eaa3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff64eaa300c     140695858458636        r8  0x7d71e0           8221152              * rip    0x7ff64eaa1460     <Add_Node.Add_Node_…
  rbx 0x32               50                     r9  0x7d3708           8206088                eflags 0x202              [ IF ]
  rcx 0x32               50                     r10 0x4384ae56ecda     74237139676378         cs     0x33               51
  rdx 0x7cded0           8183504                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0x7ff64eaa3000     140695858458624        ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000000    0x00007ff64eaa1518
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff64eaa3000` goes into `r12`. This is the address of `Root`.
- **Registers:**  `r12` was `0x1` and is now `0x7ff64eaa3000`. `rip` was `0x7ff64eaa1459` and is now `0x7ff64eaa1460`. The instruction is 7 bytes long (`4c 8d 25 a0 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 450, line 66: `mov rax, [r12]`

*load address of the node*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1460 <Add_Node.Add_Node_Look>:    mov    rax,QWORD PTR [r12]
(gdb) x/8xb 0x7ff64eaa3000
0x7ff64eaa3000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7d71e0           8221152              * rip    0x7ff64eaa1464     <Add_Node.Add_Node_…
  rbx 0x32               50                     r9  0x7d3708           8206088                eflags 0x202              [ IF ]
  rcx 0x32               50                     r10 0x4384ae56ecda     74237139676378         cs     0x33               51
  rdx 0x7cded0           8183504                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff64eaa3000     140695858458624        ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000000    0x00007ff64eaa1518
(gdb) x/8xb 0x7ff64eaa3000
0x7ff64eaa3000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x7ff64eaa3000`. That is the address: `0x7ff64eaa3000`. That is the place that we call `Root`. It copies 8 bytes from the memory at `[r12]` into `rax`. The number is `0`. Before, `rax` held `0x7ff64eaa300c`. That old number is gone now. The memory at `[r12]` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x7ff64eaa300c` and is now `0x0`. `rip` was `0x7ff64eaa1460` and is now `0x7ff64eaa1464`. The instruction is 4 bytes long (`49 8b 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff64eaa3000` (`Root`): `00 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 13 of 450, line 67: `cmp rax, 0`

*is this place free?*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1464 <Add_Node.Add_Node_Look+4>:    cmp    rax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71e0           8221152              * rip    0x7ff64eaa1468     <Add_Node.Add_Node_…
  rbx 0x32               50                     r9  0x7d3708           8206088              * eflags 0x246              [ PF ZF IF ]
  rcx 0x32               50                     r10 0x4384ae56ecda     74237139676378         cs     0x33               51
  rdx 0x7cded0           8183504                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff64eaa3000     140695858458624        ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000000    0x00007ff64eaa1518
```

- **What:** `cmp` compares `rax`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff64eaa1464` and is now `0x7ff64eaa1468`. The instruction is 4 bytes long (`48 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 450, line 68: `je .Add_Node_Make`

*yes, the number belongs here*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1468 <Add_Node.Add_Node_Look+8>:    je     0x7ff64eaa1478 <Add_Node.Add_Node_Make>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71e0           8221152              * rip    0x7ff64eaa1478     <Add_Node.Add_Node_…
  rbx 0x32               50                     r9  0x7d3708           8206088                eflags 0x246              [ PF ZF IF ]
  rcx 0x32               50                     r10 0x4384ae56ecda     74237139676378         cs     0x33               51
  rdx 0x7cded0           8183504                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff64eaa3000     140695858458624        ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000000    0x00007ff64eaa1518
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Add_Node_Make`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff64eaa1468` and is now `0x7ff64eaa1478`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 450, line 75: `mov ecx, Node_size`

*load the size of one node*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1478 <Add_Node.Add_Node_Make>:    mov    ecx,0x18
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71e0           8221152              * rip    0x7ff64eaa147d     <Add_Node.Add_Node_…
  rbx 0x32               50                     r9  0x7d3708           8206088                eflags 0x246              [ PF ZF IF ]
* rcx 0x18               24                     r10 0x4384ae56ecda     74237139676378         cs     0x33               51
  rdx 0x7cded0           8183504                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff64eaa3000     140695858458624        ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000000    0x00007ff64eaa1518
```

- **What:** It puts the number 24 (in hex `0x18`) into `ecx`. That fills 4 bytes. Before, `ecx` held 50 (in hex `0x32`). That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x32` and is now `0x18`. `rip` was `0x7ff64eaa1478` and is now `0x7ff64eaa147d`. The instruction is 5 bytes long (`b9 18 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 450, line 76: `call malloc`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x7ff64eaa147d <Add_Node.Add_Node_Make+5>:    call   0x7ff64eaa28f8 <malloc>
(gdb) nexti
(gdb) info registers
* rax 0x7cdf10           8183568              * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1482     <Add_Node.Add_Node_…
  rbx 0x32               50                   * r9  0x7c0070           8126576              * eflags 0x206              [ PF IF ]
* rcx 0x7c0000           8126464              * r10 0x1                1                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff64eaa3000     140695858458624        ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000032    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000000    0x00007ff64eaa1518
```

- **What:** It calls a function that we did not write: `malloc`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 8183568 (in hex `0x7cdf10`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7cdf10`. `rcx` was `0x18` and is now `0x7c0000`. `rdx` was `0x7cded0` and is now `0x10000`. `r8` was `0x7d71e0` and is now `0x7ffffffffffffffc`. `r9` was `0x7d3708` and is now `0x7c0070`. `r10` was `0x4384ae56ecda` and is now `0x1`. `r11` was `0x5ffe88` and is now `0x1`. `rip` was `0x7ff64eaa147d` and is now `0x7ff64eaa1482`. The instruction is 5 bytes long (`e8 76 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 17 of 450, line 77: `mov qword [rax+Node.left], 0`

*nothing on the smaller side*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1482 <Add_Node.Add_Node_Make+10>:    mov    QWORD PTR [rax],0x0
(gdb) x/8xb 0x7cdf10
0x7cdf10:    0x0d    0xf0    0xad    0xba    0x0d    0xf0    0xad    0xba
(gdb) stepi
(gdb) info registers
  rax 0x7cdf10           8183568                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1489     <Add_Node.Add_Node_…
  rbx 0x32               50                     r9  0x7c0070           8126576                eflags 0x206              [ PF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff64eaa3000     140695858458624        ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000032    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000000    0x00007ff64eaa1518
(gdb) x/8xb 0x7cdf10
0x7cdf10:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds 8183568 (in hex `0x7cdf10`). That is the address: `0x7cdf10`. It puts the number `0` into the memory at `[rax+Node.left]`. That fills 8 bytes. Before, the memory at `[rax+Node.left]` held `0xbaadf00dbaadf00d`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff64eaa1482` and is now `0x7ff64eaa1489`. The instruction is 7 bytes long (`48 c7 00 00 00 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7cdf10` were `0d f0 ad ba 0d f0 ad ba` and are now `00 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `0`.

**This page shows the steps 1 to 150 of the 164 steps of `chain`.** You find all of them in the extra book [41-links.pdf](../textbook/steps/41-links.pdf).

**This page shows the steps 1 to 17 of the 450 steps of `tree`.** You find all of them in the extra book [41-links.pdf](../textbook/steps/41-links.pdf).

The other steps follow in [Week 56a](../WEEK056/WEEK056a.md).

---

## More Programs

The extra book [41-links.pdf](../textbook/steps/41-links.pdf) shows the steps of the other programs of this chapter, too: `broken` (21), `fixed` (26), `height` (543), `order` (21), `snake` (454), `turn` (138).

[Back to Week 55](WEEK055.md)
