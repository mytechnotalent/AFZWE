# Week 63a: Every Line and Every Step in GDB

This is the second notebook of [Week 63](WEEK063.md), *Threads: A Second Worker and the Lost Steps*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `locked.asm`: the source code

```nasm
;
; FILE: locked.asm
;
; DESCRIPTION:
; Two threads count, and no step gets lost.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern CloseHandle                                              ; closes a file
extern CreateThread                                             ; starts a thread
extern printf                                                   ; writes text on the screen
extern WaitForSingleObject                                      ; waits for a thread

global main                                                     ; let the linker see main

ROUNDS                        equ 1000000                       ; how often each thread counts
FOREVER                       equ -1                            ; wait without a limit

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Counter:
  dd        0                                                   ; both threads count here
Text:
  db        "counted %d of %d", 10, 0                           ; line for the result

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds 1 to the counter a million times.
;
; @details Nobody can come in between.
;
; @param   rcx  a number that it does not need
; @retval  eax  0
;
Work:
.Work_Start:
  mov       r10d, ROUNDS                                        ; load the rounds
.Work_Next:
  lock      inc dword [Counter]                                 ; add 1 in one single step
  dec       r10d                                                ; one round less
  jnz       .Work_Next                                          ; repeat for all
  xor       eax, eax                                            ; load 0, all is well
  ret                                                           ; the thread ends here

;
; @brief   Starts a function as a thread of its own.
;
; @details It returns at once. Both run at the same time now.
;
; @param   rcx  address of the function
; @param   rdx  a number for it
; @retval  rax  name of the thread
;
Start_Thread:
.Start_Thread_Push_Registers:
  sub       rsp, 56                                             ; 32 bytes, places 5 and 6, 8 more
  mov       r8, rcx                                             ; place 3: the function
  mov       r9, rdx                                             ; place 4: the number for it
  xor       ecx, ecx                                            ; place 1: nothing special
  xor       edx, edx                                            ; place 2: normal size of the stack
  mov       qword [rsp+32], 0                                   ; place 5: start at once
  mov       qword [rsp+40], 0                                   ; place 6: no second name
  call      CreateThread                                        ; ask Windows
.Start_Thread_Pop_Registers:
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Waits until a thread is at its end.
;
; @details While it waits, it needs no time of the processor.
;
; @param   rcx  name of the thread
; @retval  None
;
Wait_For:
.Wait_For_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the name
  mov       edx, FOREVER                                        ; wait as long as necessary
  call      WaitForSingleObject                                 ; wait
  mov       rcx, rbx                                            ; load the name
  call      CloseHandle                                         ; nobody needs it any more
.Wait_For_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Lets two threads count to the same place.
;
; @details The word lock makes one step out of three.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Work]                                         ; load address of the function
  mov       edx, 0                                              ; load the number for it
  call      Start_Thread                                        ; start the first one
  mov       rbx, rax                                            ; keep its name
  lea       rcx, [Work]                                         ; load address of the function
  mov       edx, 1                                              ; load the number for it
  call      Start_Thread                                        ; start the second one
  mov       r12, rax                                            ; keep its name
  mov       rcx, rbx                                            ; load the first name
  call      Wait_For                                            ; wait for its end
  mov       rcx, r12                                            ; load the second name
  call      Wait_For                                            ; wait for its end
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, [Counter]                                      ; load the counter
  mov       r8d, 2*ROUNDS                                       ; load the right number
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                        | **What it does**                                             |
| -------- | ------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                   | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern CloseHandle`            | `CloseHandle` is not in this file. The linker finds it in a library. |
| 15       | `extern CreateThread`           | `CreateThread` is not in this file. The linker finds it in a library. |
| 16       | `extern printf`                 | `printf` is not in this file. The linker finds it in a library. |
| 17       | `extern WaitForSingleObject`    | `WaitForSingleObject` is not in this file. The linker finds it in a library. |
| 19       | `global main`                   | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 21       | `ROUNDS equ 1000000`            | It gives a number a name: `ROUNDS` means `1000000` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 22       | `FOREVER equ -1`                | It gives a number a name: `FOREVER` means `-1` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 28       | `section .data`                 | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 29       | `Counter:`                      | A name for the memory that follows. In the code, `Counter` is the address of its first byte, and `[Counter]` is what lies there. |
| 30       | `dd 0`                          | It writes a number into memory. `dd` means 4 bytes for each number. |
| 31       | `Text:`                         | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 32       | `db "counted %d of %d", 10, 0`  | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 38       | `section .text`                 | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 48       | `Work:`                         | The function `Work` begins here. What it does: Adds 1 to the counter a million times. |
| 49       | `.Work_Start:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Work_Start`. |
| 50       | `mov r10d, ROUNDS`              | It puts the number `ROUNDS` (that is 1000000) into `r10d`. The old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 51       | `.Work_Next:`                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Work_Next`. |
| 52       | `lock inc dword [Counter]`      | `lock` keeps all other processors away from this memory until the instruction is done. It adds 1 to the memory at the place that is called `Counter` (4 bytes). It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 53       | `dec r10d`                      | It subtracts 1 from `r10d` (4 bytes). Writing to `r10d` sets the upper half of `r10` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 54       | `jnz .Work_Next`                | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Work_Next`. If no, it simply goes on with the next line. |
| 55       | `xor eax, eax`                  | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 56       | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 67       | `Start_Thread:`                 | The function `Start_Thread` begins here. What it does: Starts a function as a thread of its own. |
| 68       | `.Start_Thread_Push_Registers:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Start_Thread_Push_Registers`. |
| 69       | `sub rsp, 56`                   | It makes `rsp` 56 smaller. That takes 56 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 70       | `mov r8, rcx`                   | It copies the number in `rcx` into `r8`. `rcx` keeps its number, the old number in `r8` is gone. No flag changes. |
| 71       | `mov r9, rdx`                   | It copies the number in `rdx` into `r9`. `rdx` keeps its number, the old number in `r9` is gone. No flag changes. |
| 72       | `xor ecx, ecx`                  | It compares `ecx` with itself, bit by bit. Equal bits give 0, so `ecx` becomes 0. This is the short way to write 0 into a register. Writing to `ecx` sets the upper half of `rcx` to 0. ZF becomes 1. |
| 73       | `xor edx, edx`                  | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 74       | `mov qword [rsp+32], 0`         | It copies the number 0 into the memory at the address in `rsp` plus 32 (8 bytes). The old number there is gone. No flag changes. |
| 75       | `mov qword [rsp+40], 0`         | It copies the number 0 into the memory at the address in `rsp` plus 40 (8 bytes). The old number there is gone. No flag changes. |
| 76       | `call CreateThread`             | It calls the function `CreateThread`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `CreateThread`. When `CreateThread` is done, its `ret` comes back to the next line. What `CreateThread` does: starts a thread. |
| 77       | `.Start_Thread_Pop_Registers:`  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Start_Thread_Pop_Registers`. |
| 78       | `add rsp, 56`                   | It adds 56 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 79       | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 89       | `Wait_For:`                     | The function `Wait_For` begins here. What it does: Waits until a thread is at its end. |
| 90       | `.Wait_For_Push_Registers:`     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Wait_For_Push_Registers`. |
| 91       | `push rbx`                      | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 92       | `sub rsp, 32`                   | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 93       | `mov rbx, rcx`                  | It copies the number in `rcx` into `rbx`. `rcx` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 94       | `mov edx, FOREVER`              | It puts the number `FOREVER` (that is -1) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 95       | `call WaitForSingleObject`      | It calls the function `WaitForSingleObject`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `WaitForSingleObject`. When `WaitForSingleObject` is done, its `ret` comes back to the next line. What `WaitForSingleObject` does: waits for a thread. |
| 96       | `mov rcx, rbx`                  | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 97       | `call CloseHandle`              | It calls the function `CloseHandle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `CloseHandle`. When `CloseHandle` is done, its `ret` comes back to the next line. What `CloseHandle` does: closes a file. |
| 98       | `.Wait_For_Pop_Registers:`      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Wait_For_Pop_Registers`. |
| 99       | `add rsp, 32`                   | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 100      | `pop rbx`                       | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 101      | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 111      | `main:`                         | The function `main` begins here. What it does: Lets two threads count to the same place. |
| 112      | `.main_Push_Registers:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 113      | `push rbx`                      | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 114      | `push r12`                      | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 115      | `sub rsp, 40`                   | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 116      | `lea rcx, [Work]`               | It works out the address of `Work` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 117      | `mov edx, 0`                    | It puts the number 0 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 118      | `call Start_Thread`             | It calls the function `Start_Thread`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Thread`. When `Start_Thread` is done, its `ret` comes back to the next line. What `Start_Thread` does: Starts a function as a thread of its own. |
| 119      | `mov rbx, rax`                  | It copies the number in `rax` into `rbx`. `rax` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 120      | `lea rcx, [Work]`               | It works out the address of `Work` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 121      | `mov edx, 1`                    | It puts the number 1 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 122      | `call Start_Thread`             | It calls the function `Start_Thread`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Thread`. When `Start_Thread` is done, its `ret` comes back to the next line. What `Start_Thread` does: Starts a function as a thread of its own. |
| 123      | `mov r12, rax`                  | It copies the number in `rax` into `r12`. `rax` keeps its number, the old number in `r12` is gone. No flag changes. |
| 124      | `mov rcx, rbx`                  | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 125      | `call Wait_For`                 | It calls the function `Wait_For`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Wait_For`. When `Wait_For` is done, its `ret` comes back to the next line. What `Wait_For` does: Waits until a thread is at its end. |
| 126      | `mov rcx, r12`                  | It copies the number in `r12` into `rcx`. `r12` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 127      | `call Wait_For`                 | It calls the function `Wait_For`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Wait_For`. When `Wait_For` is done, its `ret` comes back to the next line. What `Wait_For` does: Waits until a thread is at its end. |
| 128      | `lea rcx, [Text]`               | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 129      | `mov edx, [Counter]`            | It goes to the memory at the place that is called `Counter`, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 130      | `mov r8d, 2*ROUNDS`             | It puts the number `2*ROUNDS` into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 131      | `call printf`                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 132      | `.main_Pop_Registers:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 133      | `xor eax, eax`                  | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 134      | `add rsp, 40`                   | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 135      | `pop r12`                       | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 136      | `pop rbx`                       | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 137      | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `locked` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK063
PS> nasm -f win64 locked.asm
PS> gcc locked.obj -o locked.exe
PS> gdb -q .\locked.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff719e714af in main ()
(gdb) x/i $rip
=> 0x7ff719e714af <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 63 locked
```

> **This program has more than one thread.** While you do one step, the other thread works, too, and the system decides who comes first. So your steps can come in another order than ours, and a loop that waits can turn more often or less often. That is not a mistake. It is exactly what this lesson is about. Go by the line that `x/i $rip` shows, and find its words in the steps of the book.

#### Step 1 of 73, line 113: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff719e714af <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff719e77170     140699268247920        r8  0x67bdf0           6798832              * rip    0x7ff719e714b0     <main+1>
  rbx 0x7ff719e77040     140699268247616        r9  0x67cfd8           6803416                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xff982c45abbe     281029042875326        cs     0x33               51
  rdx 0x67bdb0           6798768                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff719e77040    0x00007ff719e710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff719e71510
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff719e77040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff719e714af` and is now `0x7ff719e714b0`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 e7 19 f7 7f 00 00`. As a number that is `0x7ff719e77040`.

#### Step 2 of 73, line 114: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff719e714b0 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff719e77170     140699268247920        r8  0x67bdf0           6798832              * rip    0x7ff719e714b2     <main+3>
  rbx 0x7ff719e77040     140699268247616        r9  0x67cfd8           6803416                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xff982c45abbe     281029042875326        cs     0x33               51
  rdx 0x67bdb0           6798768                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff719e77040
0x5ffe88:    0x00007ff719e710c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff719e71510    0x00000000005ffedc
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff719e714b0` and is now `0x7ff719e714b2`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 73, line 115: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff719e714b2 <main+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff719e77170     140699268247920        r8  0x67bdf0           6798832              * rip    0x7ff719e714b6     <main+7>
  rbx 0x7ff719e77040     140699268247616        r9  0x67cfd8           6803416                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xff982c45abbe     281029042875326        cs     0x33               51
  rdx 0x67bdb0           6798768                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff719e77040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff719e77040    0x00007ff719e710c9
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291064 (in hex `0x5ffe78`). The processor calculates 6291064 − 40 = 6291024 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe50`. `rip` was `0x7ff719e714b2` and is now `0x7ff719e714b6`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 73, line 116: `lea rcx, [Work]`

*load address of the function*

```text
(gdb) x/i $rip
=> 0x7ff719e714b6 <main+7>:    lea    rcx,[rip+0xffffffffffffff93]        # 0x7ff719e71450 <Work.Work_Start>
(gdb) stepi
(gdb) info registers
  rax 0x7ff719e77170     140699268247920        r8  0x67bdf0           6798832              * rip    0x7ff719e714bd     <main+14>
  rbx 0x7ff719e77040     140699268247616        r9  0x67cfd8           6803416                eflags 0x206              [ PF IF ]
* rcx 0x7ff719e71450     140699268224080        r10 0xff982c45abbe     281029042875326        cs     0x33               51
  rdx 0x67bdb0           6798768                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff719e77040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff719e77040    0x00007ff719e710c9
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff719e71450` goes into `rcx`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff719e71450`. `rip` was `0x7ff719e714b6` and is now `0x7ff719e714bd`. The instruction is 7 bytes long (`48 8d 0d 93 ff ff ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 73, line 117: `mov edx, 0`

*load the number for it*

```text
(gdb) x/i $rip
=> 0x7ff719e714bd <main+14>:    mov    edx,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7ff719e77170     140699268247920        r8  0x67bdf0           6798832              * rip    0x7ff719e714c2     <main+19>
  rbx 0x7ff719e77040     140699268247616        r9  0x67cfd8           6803416                eflags 0x206              [ PF IF ]
  rcx 0x7ff719e71450     140699268224080        r10 0xff982c45abbe     281029042875326        cs     0x33               51
* rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff719e77040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff719e77040    0x00007ff719e710c9
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `0` into `edx`. That fills 4 bytes. Before, `edx` held `0x67bdb0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x67bdb0` and is now `0x0`. `rip` was `0x7ff719e714bd` and is now `0x7ff719e714c2`. The instruction is 5 bytes long (`ba 00 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 73, line 118: `call Start_Thread`

*start the first one*

```text
(gdb) x/i $rip
=> 0x7ff719e714c2 <main+19>:    call   0x7ff719e71465 <Start_Thread.Start_Thread_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff719e77170     140699268247920        r8  0x67bdf0           6798832              * rip    0x7ff719e71465     <Start_Thread.Start…
  rbx 0x7ff719e77040     140699268247616        r9  0x67cfd8           6803416                eflags 0x206              [ PF IF ]
  rcx 0x7ff719e71450     140699268224080        r10 0xff982c45abbe     281029042875326        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff719e714c7    0x00007ff719e77040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff719e77040
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff719e714c7`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Start_Thread`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff719e714c2` and is now `0x7ff719e71465`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `c7 14 e7 19 f7 7f 00 00`. As a number that is `0x7ff719e714c7`.

#### Step 7 of 73, line 69: `sub rsp, 56`

*32 bytes, places 5 and 6, 8 more*

```text
(gdb) x/i $rip
=> 0x7ff719e71465 <Start_Thread.Start_Thread_Push_Registers>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x7ff719e77170     140699268247920        r8  0x67bdf0           6798832              * rip    0x7ff719e71469     <Start_Thread.Start…
  rbx 0x7ff719e77040     140699268247616        r9  0x67cfd8           6803416              * eflags 0x202              [ IF ]
  rcx 0x7ff719e71450     140699268224080        r10 0xff982c45abbe     281029042875326        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe10           0x5ffe10               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff719e77048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000002f    0x00007ff719e714c7
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291016 (in hex `0x5ffe48`). The processor calculates 6291016 − 56 = 6290960 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe10`. `rip` was `0x7ff719e71465` and is now `0x7ff719e71469`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 8 of 73, line 70: `mov r8, rcx`

*place 3: the function*

```text
(gdb) x/i $rip
=> 0x7ff719e71469 <Start_Thread.Start_Thread_Push_Registers+4>:    mov    r8,rcx
(gdb) stepi
(gdb) info registers
  rax 0x7ff719e77170     140699268247920      * r8  0x7ff719e71450     140699268224080      * rip    0x7ff719e7146c     <Start_Thread.Start…
  rbx 0x7ff719e77040     140699268247616        r9  0x67cfd8           6803416                eflags 0x202              [ IF ]
  rcx 0x7ff719e71450     140699268224080        r10 0xff982c45abbe     281029042875326        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff719e77048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000002f    0x00007ff719e714c7
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rcx` into `r8`. The number is `0x7ff719e71450`. Before, `r8` held `0x67bdf0`. That old number is gone now. `rcx` still holds its number, because `mov` only copies.
- **Registers:**  `r8` was `0x67bdf0` and is now `0x7ff719e71450`. `rip` was `0x7ff719e71469` and is now `0x7ff719e7146c`. The instruction is 3 bytes long (`49 89 c8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 73, line 71: `mov r9, rdx`

*place 4: the number for it*

```text
(gdb) x/i $rip
=> 0x7ff719e7146c <Start_Thread.Start_Thread_Push_Registers+7>:    mov    r9,rdx
(gdb) stepi
(gdb) info registers
  rax 0x7ff719e77170     140699268247920        r8  0x7ff719e71450     140699268224080      * rip    0x7ff719e7146f     <Start_Thread.Start…
  rbx 0x7ff719e77040     140699268247616      * r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ff719e71450     140699268224080        r10 0xff982c45abbe     281029042875326        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff719e77048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000002f    0x00007ff719e714c7
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rdx` into `r9`. The number is `0`. Before, `r9` held `0x67cfd8`. That old number is gone now. `rdx` still holds its number, because `mov` only copies.
- **Registers:**  `r9` was `0x67cfd8` and is now `0x0`. `rip` was `0x7ff719e7146c` and is now `0x7ff719e7146f`. The instruction is 3 bytes long (`49 89 d1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 73, line 72: `xor ecx, ecx`

*place 1: nothing special*

```text
(gdb) x/i $rip
=> 0x7ff719e7146f <Start_Thread.Start_Thread_Push_Registers+10>:    xor    ecx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff719e77170     140699268247920        r8  0x7ff719e71450     140699268224080      * rip    0x7ff719e71471     <Start_Thread.Start…
  rbx 0x7ff719e77040     140699268247616        r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
* rcx 0x0                0                      r10 0xff982c45abbe     281029042875326        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff719e77048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000002f    0x00007ff719e714c7
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ecx`. Before, it held 434574416 (in hex `0x19e71450`).
- **Registers:**  `rcx` was `0x7ff719e71450` and is now `0x0`. `rip` was `0x7ff719e7146f` and is now `0x7ff719e71471`. The instruction is 2 bytes long (`31 c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 73, line 73: `xor edx, edx`

*place 2: normal size of the stack*

```text
(gdb) x/i $rip
=> 0x7ff719e71471 <Start_Thread.Start_Thread_Push_Registers+12>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x7ff719e77170     140699268247920        r8  0x7ff719e71450     140699268224080      * rip    0x7ff719e71473     <Start_Thread.Start…
  rbx 0x7ff719e77040     140699268247616        r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0xff982c45abbe     281029042875326        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff719e77048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000002f    0x00007ff719e714c7
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held `0`.
- **Registers:**  `rip` was `0x7ff719e71471` and is now `0x7ff719e71473`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 73, line 74: `mov qword [rsp+32], 0`

*place 5: start at once*

```text
(gdb) x/i $rip
=> 0x7ff719e71473 <Start_Thread.Start_Thread_Push_Registers+14>:    mov    QWORD PTR [rsp+0x20],0x0
(gdb) x/8xb 0x5ffe30
0x5ffe30:    0xc0    0x98    0xfe    0x15    0xfd    0x7f    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff719e77170     140699268247920        r8  0x7ff719e71450     140699268224080      * rip    0x7ff719e7147c     <Start_Thread.Start…
  rbx 0x7ff719e77040     140699268247616        r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0xff982c45abbe     281029042875326        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff719e77048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x00000000005ffe90
0x5ffe40:    0x000000000000002f    0x00007ff719e714c7
(gdb) x/8xb 0x5ffe30
0x5ffe30:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6290960 (in hex `0x5ffe10`). It calculates `rsp+0x20` and gets `0x5ffe30`. It puts the number `0` into the memory at `[rsp+32]`. That fills 8 bytes. Before, the memory at `[rsp+32]` held `0x7ffd15fe98c0`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff719e71473` and is now `0x7ff719e7147c`. The instruction is 9 bytes long (`48 c7 44 24 20 00 00 00 00`), so the next one begins 9 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe30` were `c0 98 fe 15 fd 7f 00 00` and are now `00 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `0`.

#### Step 13 of 73, line 75: `mov qword [rsp+40], 0`

*place 6: no second name*

```text
(gdb) x/i $rip
=> 0x7ff719e7147c <Start_Thread.Start_Thread_Push_Registers+23>:    mov    QWORD PTR [rsp+0x28],0x0
(gdb) x/8xb 0x5ffe38
0x5ffe38:    0x90    0xfe    0x5f    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff719e77170     140699268247920        r8  0x7ff719e71450     140699268224080      * rip    0x7ff719e71485     <Start_Thread.Start…
  rbx 0x7ff719e77040     140699268247616        r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0xff982c45abbe     281029042875326        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff719e77048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x000000000000002f    0x00007ff719e714c7
(gdb) x/8xb 0x5ffe38
0x5ffe38:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6290960 (in hex `0x5ffe10`). It calculates `rsp+0x28` and gets `0x5ffe38`. It puts the number `0` into the memory at `[rsp+40]`. That fills 8 bytes. Before, the memory at `[rsp+40]` held `0x5ffe90`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff719e7147c` and is now `0x7ff719e71485`. The instruction is 9 bytes long (`48 c7 44 24 28 00 00 00 00`), so the next one begins 9 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe38` were `90 fe 5f 00 00 00 00 00` and are now `00 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `0`.

#### Step 14 of 73, line 76: `call CreateThread`

*ask Windows*

```text
(gdb) x/i $rip
=> 0x7ff719e71485 <Start_Thread.Start_Thread_Push_Registers+32>:    call   0x7ff719e72918 <CreateThread>
(gdb) nexti
(gdb) info registers
* rax 0xb4               180                  * r8  0x5ff6a8           6289064              * rip    0x7ff719e7148a     <Start_Thread.Start…
  rbx 0x7ff719e77040     140699268247616        r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0xc3e7816d2c630000 -4330350210797338624 * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff719e77048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x000000000000002f    0x00007ff719e714c7
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `CreateThread`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 180 (in hex `0xb4`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff719e77170` and is now `0xb4`. `rcx` was `0x0` and is now `0xc3e7816d2c630000`. `r8` was `0x7ff719e71450` and is now `0x5ff6a8`. `r10` was `0xff982c45abbe` and is now `0x0`. `r11` was `0x5ffe88` and is now `0x246`. `rip` was `0x7ff719e71485` and is now `0x7ff719e7148a`. The instruction is 5 bytes long (`e8 8e 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 15 of 73, line 78: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff719e7148a <Start_Thread.Start_Thread_Pop_Registers>:    add    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0xb4               180                    r8  0x5ff6a8           6289064              * rip    0x7ff719e7148e     <Start_Thread.Start…
  rbx 0x7ff719e77040     140699268247616        r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0xc3e7816d2c630000 -4330350210797338624   r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff719e714c7    0x00007ff719e77040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff719e77040
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6290960 (in hex `0x5ffe10`). The processor calculates 6290960 + 56 = 6291016 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe10` and is now `0x5ffe48`. `rip` was `0x7ff719e7148a` and is now `0x7ff719e7148e`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 16 of 73, line 79: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff719e7148e <Start_Thread.Start_Thread_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0xb4               180                    r8  0x5ff6a8           6289064              * rip    0x7ff719e714c7     <main+24>
  rbx 0x7ff719e77040     140699268247616        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0xc3e7816d2c630000 -4330350210797338624   r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff719e77040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff719e77040    0x00007ff719e710c9
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff719e714c7`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff719e7148e` and is now `0x7ff719e714c7`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `c7 14 e7 19 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 17 of 73, line 119: `mov rbx, rax`

*keep its name*

```text
(gdb) x/i $rip
=> 0x7ff719e714c7 <main+24>:    mov    rbx,rax
(gdb) stepi
[New Thread 26172.0x4570]
(gdb) info registers
  rax 0xb4               180                    r8  0x5ff6a8           6289064              * rip    0x7ff719e714ca     <main+27>
* rbx 0xb4               180                    r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0xc3e7816d2c630000 -4330350210797338624   r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff719e77040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff719e77040    0x00007ff719e710c9
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rax` into `rbx`. The number is 180 (in hex `0xb4`). Before, `rbx` held `0x7ff719e77040`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x7ff719e77040` and is now `0xb4`. `rip` was `0x7ff719e714c7` and is now `0x7ff719e714ca`. The instruction is 3 bytes long (`48 89 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 73, line 120: `lea rcx, [Work]`

*load address of the function*

```text
(gdb) x/i $rip
=> 0x7ff719e714ca <main+27>:    lea    rcx,[rip+0xffffffffffffff7f]        # 0x7ff719e71450 <Work.Work_Start>
(gdb) stepi
(gdb) info registers
  rax 0xb4               180                    r8  0x5ff6a8           6289064              * rip    0x7ff719e714d1     <main+34>
  rbx 0xb4               180                    r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff719e71450     140699268224080        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff719e77040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff719e77040    0x00007ff719e710c9
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff719e71450` goes into `rcx`.
- **Registers:**  `rcx` was `0xc3e7816d2c630000` and is now `0x7ff719e71450`. `rip` was `0x7ff719e714ca` and is now `0x7ff719e714d1`. The instruction is 7 bytes long (`48 8d 0d 7f ff ff ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 73, line 121: `mov edx, 1`

*load the number for it*

```text
(gdb) x/i $rip
=> 0x7ff719e714d1 <main+34>:    mov    edx,0x1
(gdb) stepi
(gdb) info registers
  rax 0xb4               180                    r8  0x5ff6a8           6289064              * rip    0x7ff719e714d6     <main+39>
  rbx 0xb4               180                    r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x7ff719e71450     140699268224080        r10 0x0                0                      cs     0x33               51
* rdx 0x1                1                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff719e77040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff719e77040    0x00007ff719e710c9
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `1` into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x1`. `rip` was `0x7ff719e714d1` and is now `0x7ff719e714d6`. The instruction is 5 bytes long (`ba 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 73, line 122: `call Start_Thread`

*start the second one*

```text
(gdb) x/i $rip
=> 0x7ff719e714d6 <main+39>:    call   0x7ff719e71465 <Start_Thread.Start_Thread_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xb4               180                    r8  0x5ff6a8           6289064              * rip    0x7ff719e71465     <Start_Thread.Start…
  rbx 0xb4               180                    r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x7ff719e71450     140699268224080        r10 0x0                0                      cs     0x33               51
  rdx 0x1                1                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff719e714db    0x00007ff719e77040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff719e77040
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff719e714db`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Start_Thread`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff719e714d6` and is now `0x7ff719e71465`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `db 14 e7 19 f7 7f 00 00`. As a number that is `0x7ff719e714db`.

#### Step 21 of 73, line 69: `sub rsp, 56`

*32 bytes, places 5 and 6, 8 more*

```text
(gdb) x/i $rip
=> 0x7ff719e71465 <Start_Thread.Start_Thread_Push_Registers>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0xb4               180                    r8  0x5ff6a8           6289064              * rip    0x7ff719e71469     <Start_Thread.Start…
  rbx 0xb4               180                    r9  0x0                0                    * eflags 0x202              [ IF ]
  rcx 0x7ff719e71450     140699268224080        r10 0x0                0                      cs     0x33               51
  rdx 0x1                1                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe10           0x5ffe10               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff719e77048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x000000000000002f    0x00007ff719e714db
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291016 (in hex `0x5ffe48`). The processor calculates 6291016 − 56 = 6290960 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe10`. `rip` was `0x7ff719e71465` and is now `0x7ff719e71469`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 22 of 73, line 70: `mov r8, rcx`

*place 3: the function*

```text
(gdb) x/i $rip
=> 0x7ff719e71469 <Start_Thread.Start_Thread_Push_Registers+4>:    mov    r8,rcx
(gdb) stepi
(gdb) info registers
  rax 0xb4               180                  * r8  0x7ff719e71450     140699268224080      * rip    0x7ff719e7146c     <Start_Thread.Start…
  rbx 0xb4               180                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ff719e71450     140699268224080        r10 0x0                0                      cs     0x33               51
  rdx 0x1                1                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff719e77048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x000000000000002f    0x00007ff719e714db
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rcx` into `r8`. The number is `0x7ff719e71450`. Before, `r8` held `0x5ff6a8`. That old number is gone now. `rcx` still holds its number, because `mov` only copies.
- **Registers:**  `r8` was `0x5ff6a8` and is now `0x7ff719e71450`. `rip` was `0x7ff719e71469` and is now `0x7ff719e7146c`. The instruction is 3 bytes long (`49 89 c8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 73, line 71: `mov r9, rdx`

*place 4: the number for it*

```text
(gdb) x/i $rip
=> 0x7ff719e7146c <Start_Thread.Start_Thread_Push_Registers+7>:    mov    r9,rdx
(gdb) stepi
(gdb) info registers
  rax 0xb4               180                    r8  0x7ff719e71450     140699268224080      * rip    0x7ff719e7146f     <Start_Thread.Start…
  rbx 0xb4               180                  * r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x7ff719e71450     140699268224080        r10 0x0                0                      cs     0x33               51
  rdx 0x1                1                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff719e77048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x000000000000002f    0x00007ff719e714db
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rdx` into `r9`. The number is `1`. Before, `r9` held `0`. That old number is gone now. `rdx` still holds its number, because `mov` only copies.
- **Registers:**  `r9` was `0x0` and is now `0x1`. `rip` was `0x7ff719e7146c` and is now `0x7ff719e7146f`. The instruction is 3 bytes long (`49 89 d1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 73, line 72: `xor ecx, ecx`

*place 1: nothing special*

```text
(gdb) x/i $rip
=> 0x7ff719e7146f <Start_Thread.Start_Thread_Push_Registers+10>:    xor    ecx,ecx
(gdb) stepi
(gdb) info registers
  rax 0xb4               180                    r8  0x7ff719e71450     140699268224080      * rip    0x7ff719e71471     <Start_Thread.Start…
  rbx 0xb4               180                    r9  0x1                1                    * eflags 0x246              [ PF ZF IF ]
* rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x1                1                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff719e77048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x000000000000002f    0x00007ff719e714db
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ecx`. Before, it held 434574416 (in hex `0x19e71450`).
- **Registers:**  `rcx` was `0x7ff719e71450` and is now `0x0`. `rip` was `0x7ff719e7146f` and is now `0x7ff719e71471`. The instruction is 2 bytes long (`31 c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 73, line 73: `xor edx, edx`

*place 2: normal size of the stack*

```text
(gdb) x/i $rip
=> 0x7ff719e71471 <Start_Thread.Start_Thread_Push_Registers+12>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0xb4               180                    r8  0x7ff719e71450     140699268224080      * rip    0x7ff719e71473     <Start_Thread.Start…
  rbx 0xb4               180                    r9  0x1                1                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff719e77048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x000000000000002f    0x00007ff719e714db
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held `1`.
- **Registers:**  `rdx` was `0x1` and is now `0x0`. `rip` was `0x7ff719e71471` and is now `0x7ff719e71473`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 73, line 74: `mov qword [rsp+32], 0`

*place 5: start at once*

```text
(gdb) x/i $rip
=> 0x7ff719e71473 <Start_Thread.Start_Thread_Push_Registers+14>:    mov    QWORD PTR [rsp+0x20],0x0
(gdb) x/8xb 0x5ffe30
0x5ffe30:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xb4               180                    r8  0x7ff719e71450     140699268224080      * rip    0x7ff719e7147c     <Start_Thread.Start…
  rbx 0xb4               180                    r9  0x1                1                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff719e77048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x000000000000002f    0x00007ff719e714db
(gdb) x/8xb 0x5ffe30
0x5ffe30:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6290960 (in hex `0x5ffe10`). It calculates `rsp+0x20` and gets `0x5ffe30`. It puts the number `0` into the memory at `[rsp+32]`. That fills 8 bytes. The same number was already there, so nothing looks different, but the copy did happen.
- **Registers:**  `rip` was `0x7ff719e71473` and is now `0x7ff719e7147c`. The instruction is 9 bytes long (`48 c7 44 24 20 00 00 00 00`), so the next one begins 9 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x5ffe30`: `00 00 00 00 00 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 27 of 73, line 75: `mov qword [rsp+40], 0`

*place 6: no second name*

```text
(gdb) x/i $rip
=> 0x7ff719e7147c <Start_Thread.Start_Thread_Push_Registers+23>:    mov    QWORD PTR [rsp+0x28],0x0
(gdb) x/8xb 0x5ffe38
0x5ffe38:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xb4               180                    r8  0x7ff719e71450     140699268224080      * rip    0x7ff719e71485     <Start_Thread.Start…
  rbx 0xb4               180                    r9  0x1                1                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff719e77048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x000000000000002f    0x00007ff719e714db
(gdb) x/8xb 0x5ffe38
0x5ffe38:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6290960 (in hex `0x5ffe10`). It calculates `rsp+0x28` and gets `0x5ffe38`. It puts the number `0` into the memory at `[rsp+40]`. That fills 8 bytes. The same number was already there, so nothing looks different, but the copy did happen.
- **Registers:**  `rip` was `0x7ff719e7147c` and is now `0x7ff719e71485`. The instruction is 9 bytes long (`48 c7 44 24 28 00 00 00 00`), so the next one begins 9 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x5ffe38`: `00 00 00 00 00 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 28 of 73, line 76: `call CreateThread`

*ask Windows*

```text
(gdb) x/i $rip
=> 0x7ff719e71485 <Start_Thread.Start_Thread_Push_Registers+32>:    call   0x7ff719e72918 <CreateThread>
(gdb) nexti
[New Thread 26172.0x6a08]
(gdb) info registers
* rax 0xb0               176                  * r8  0x5ff6a8           6289064              * rip    0x7ff719e7148a     <Start_Thread.Start…
  rbx 0xb4               180                  * r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0xc3e7816d2c630000 -4330350210797338624   r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff719e77048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x000000000000002f    0x00007ff719e714db
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `CreateThread`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 176 (in hex `0xb0`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xb4` and is now `0xb0`. `rcx` was `0x0` and is now `0xc3e7816d2c630000`. `r8` was `0x7ff719e71450` and is now `0x5ff6a8`. `r9` was `0x1` and is now `0x0`. `rip` was `0x7ff719e71485` and is now `0x7ff719e7148a`. The instruction is 5 bytes long (`e8 8e 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 73, line 78: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff719e7148a <Start_Thread.Start_Thread_Pop_Registers>:    add    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r8  0x5ff6a8           6289064              * rip    0x7ff719e7148e     <Start_Thread.Start…
  rbx 0xb4               180                    r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0xc3e7816d2c630000 -4330350210797338624   r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff719e714db    0x00007ff719e77040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff719e77040
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6290960 (in hex `0x5ffe10`). The processor calculates 6290960 + 56 = 6291016 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe10` and is now `0x5ffe48`. `rip` was `0x7ff719e7148a` and is now `0x7ff719e7148e`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 30 of 73, line 79: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff719e7148e <Start_Thread.Start_Thread_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r8  0x5ff6a8           6289064              * rip    0x7ff719e714db     <main+44>
  rbx 0xb4               180                    r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0xc3e7816d2c630000 -4330350210797338624   r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff719e77040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff719e77040    0x00007ff719e710c9
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0xed    0x01    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff719e714db`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff719e7148e` and is now `0x7ff719e714db`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `db 14 e7 19 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 31 of 73, line 123: `mov r12, rax`

*keep its name*

```text
(gdb) x/i $rip
=> 0x7ff719e714db <main+44>:    mov    r12,rax
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r8  0x5ff6a8           6289064              * rip    0x7ff719e714de     <main+47>
  rbx 0xb4               180                    r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0xc3e7816d2c630000 -4330350210797338624   r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0xb0               176                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff719e77040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff719e77040    0x00007ff719e710c9
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x23    0x04    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rax` into `r12`. The number is 176 (in hex `0xb0`). Before, `r12` held `1`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x1` and is now `0xb0`. `rip` was `0x7ff719e714db` and is now `0x7ff719e714de`. The instruction is 3 bytes long (`49 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 73, line 124: `mov rcx, rbx`

*load the first name*

```text
(gdb) x/i $rip
=> 0x7ff719e714de <main+47>:    mov    rcx,rbx
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r8  0x5ff6a8           6289064              * rip    0x7ff719e714e1     <main+50>
  rbx 0xb4               180                    r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0xb4               180                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb0               176                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff719e77040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff719e77040    0x00007ff719e710c9
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x29    0x06    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rcx`. The number is 180 (in hex `0xb4`). Before, `rcx` held `0xc3e7816d2c630000`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0xc3e7816d2c630000` and is now `0xb4`. `rip` was `0x7ff719e714de` and is now `0x7ff719e714e1`. The instruction is 3 bytes long (`48 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 73, line 125: `call Wait_For`

*wait for its end*

```text
(gdb) x/i $rip
=> 0x7ff719e714e1 <main+50>:    call   0x7ff719e7148f <Wait_For.Wait_For_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r8  0x5ff6a8           6289064              * rip    0x7ff719e7148f     <Wait_For.Wait_For_…
  rbx 0xb4               180                    r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0xb4               180                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb0               176                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff719e714e6    0x00007ff719e77040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff719e77040
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x61    0x08    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff719e714e6`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Wait_For`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff719e714e1` and is now `0x7ff719e7148f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `e6 14 e7 19 f7 7f 00 00`. As a number that is `0x7ff719e714e6`.

#### Step 34 of 73, line 91: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff719e7148f <Wait_For.Wait_For_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r8  0x5ff6a8           6289064              * rip    0x7ff719e71490     <Wait_For.Wait_For_…
  rbx 0xb4               180                    r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0xb4               180                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb0               176                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00000000000000b4    0x00007ff719e714e6
0x5ffe50:    0x00007ff719e77040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0xbe    0x09    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe48` becomes `0x5ffe40`. Then the number 180 (in hex `0xb4`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe40`. `rip` was `0x7ff719e7148f` and is now `0x7ff719e71490`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe40`, holds `b4 00 00 00 00 00 00 00`. As a number that is 180 (in hex `0xb4`).

#### Step 35 of 73, line 92: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff719e71490 <Wait_For.Wait_For_Push_Registers+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r8  0x5ff6a8           6289064              * rip    0x7ff719e71494     <Wait_For.Wait_For_…
  rbx 0xb4               180                    r9  0x0                0                    * eflags 0x202              [ IF ]
  rcx 0xb4               180                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb0               176                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x00000000000000b4    0x00007ff719e714e6
0x5ffe50:    0x00007ff719e77040    0x0000000000000001
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0xce    0x0c    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291008 (in hex `0x5ffe40`). The processor calculates 6291008 − 32 = 6290976 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe20`. `rip` was `0x7ff719e71490` and is now `0x7ff719e71494`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 36 of 73, line 93: `mov rbx, rcx`

*keep the name*

```text
(gdb) x/i $rip
=> 0x7ff719e71494 <Wait_For.Wait_For_Push_Registers+5>:    mov    rbx,rcx
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r8  0x5ff6a8           6289064              * rip    0x7ff719e71497     <Wait_For.Wait_For_…
  rbx 0xb4               180                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0xb4               180                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb0               176                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x00000000000000b4    0x00007ff719e714e6
0x5ffe50:    0x00007ff719e77040    0x0000000000000001
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x4b    0x10    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rcx` into `rbx`. The number is 180 (in hex `0xb4`). The same number was already there, so nothing looks different, but the copy did happen. `rcx` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff719e71494` and is now `0x7ff719e71497`. The instruction is 3 bytes long (`48 89 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 73, line 94: `mov edx, FOREVER`

*wait as long as necessary*

```text
(gdb) x/i $rip
=> 0x7ff719e71497 <Wait_For.Wait_For_Push_Registers+8>:    mov    edx,0xffffffff
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r8  0x5ff6a8           6289064              * rip    0x7ff719e7149c     <Wait_For.Wait_For_…
  rbx 0xb4               180                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0xb4               180                    r10 0x0                0                      cs     0x33               51
* rdx 0xffffffff         4294967295             r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb0               176                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x00000000000000b4    0x00007ff719e714e6
0x5ffe50:    0x00007ff719e77040    0x0000000000000001
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0xbd    0x13    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `0xffffffff` into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0xffffffff`. `rip` was `0x7ff719e71497` and is now `0x7ff719e7149c`. The instruction is 5 bytes long (`ba ff ff ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 73, line 95: `call WaitForSingleObject`

*wait*

```text
(gdb) x/i $rip
=> 0x7ff719e7149c <Wait_For.Wait_For_Push_Registers+13>:    call   0x7ff719e728c0 <WaitForSingleObject>
(gdb) nexti
[Thread 26172.0x4570 exited with code 0]
(gdb) info registers
* rax 0x0                0                    * r8  0x5ffd78           6290808              * rip    0x7ff719e714a1     <Wait_For.Wait_For_…
  rbx 0xb4               180                    r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x7ffd18976474     140725016028276        r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb0               176                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000000000b4    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x00000000000000b4
0x5ffe40:    0x00000000000000b4    0x00007ff719e714e6
0x5ffe50:    0x00007ff719e77040    0x0000000000000001
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x44    0x81    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `WaitForSingleObject`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xb0` and is now `0x0`. `rcx` was `0xb4` and is now `0x7ffd18976474`. `rdx` was `0xffffffff` and is now `0x0`. `r8` was `0x5ff6a8` and is now `0x5ffd78`. `rip` was `0x7ff719e7149c` and is now `0x7ff719e714a1`. The instruction is 5 bytes long (`e8 1f 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 39 of 73, line 96: `mov rcx, rbx`

*load the name*

```text
(gdb) x/i $rip
=> 0x7ff719e714a1 <Wait_For.Wait_For_Push_Registers+18>:    mov    rcx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x5ffd78           6290808              * rip    0x7ff719e714a4     <Wait_For.Wait_For_…
  rbx 0xb4               180                    r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0xb4               180                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb0               176                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000000000b4    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x00000000000000b4
0x5ffe40:    0x00000000000000b4    0x00007ff719e714e6
0x5ffe50:    0x00007ff719e77040    0x0000000000000001
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0xb3    0x82    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rcx`. The number is 180 (in hex `0xb4`). Before, `rcx` held `0x7ffd18976474`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x7ffd18976474` and is now `0xb4`. `rip` was `0x7ff719e714a1` and is now `0x7ff719e714a4`. The instruction is 3 bytes long (`48 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 73, line 97: `call CloseHandle`

*nobody needs it any more*

```text
(gdb) x/i $rip
=> 0x7ff719e714a4 <Wait_For.Wait_For_Push_Registers+21>:    call   0x7ff719e72920 <CloseHandle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x5ffde8           6290920              * rip    0x7ff719e714a9     <Wait_For.Wait_For_…
  rbx 0xb4               180                    r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0x7ffd189765d4     140725016028628        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb0               176                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000000000b4    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x00000000000000b4
0x5ffe40:    0x00000000000000b4    0x00007ff719e714e6
0x5ffe50:    0x00007ff719e77040    0x0000000000000001
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `CloseHandle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0xb4` and is now `0x7ffd189765d4`. `r8` was `0x5ffd78` and is now `0x5ffde8`. `rip` was `0x7ff719e714a4` and is now `0x7ff719e714a9`. The instruction is 5 bytes long (`e8 77 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 41 of 73, line 99: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff719e714a9 <Wait_For.Wait_For_Pop_Registers>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff719e714ad     <Wait_For.Wait_For_…
  rbx 0xb4               180                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189765d4     140725016028628        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb0               176                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00000000000000b4    0x00007ff719e714e6
0x5ffe50:    0x00007ff719e77040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 + 32 = 6291008 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe40`. `rip` was `0x7ff719e714a9` and is now `0x7ff719e714ad`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 42 of 73, line 100: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff719e714ad <Wait_For.Wait_For_Pop_Registers+4>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff719e714ae     <Wait_For.Wait_For_…
  rbx 0xb4               180                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189765d4     140725016028628        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb0               176                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff719e714e6    0x00007ff719e77040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff719e77040
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: 180 (in hex `0xb4`). Then `rsp` becomes 8 larger: `0x5ffe40` becomes `0x5ffe48`.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe48`. `rip` was `0x7ff719e714ad` and is now `0x7ff719e714ae`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe40`. There stood `b4 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 43 of 73, line 101: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff719e714ae <Wait_For.Wait_For_Pop_Registers+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff719e714e6     <main+55>
  rbx 0xb4               180                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189765d4     140725016028628        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb0               176                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff719e77040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff719e77040    0x00007ff719e710c9
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff719e714e6`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff719e714ae` and is now `0x7ff719e714e6`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `e6 14 e7 19 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 44 of 73, line 126: `mov rcx, r12`

*load the second name*

```text
(gdb) x/i $rip
=> 0x7ff719e714e6 <main+55>:    mov    rcx,r12
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff719e714e9     <main+58>
  rbx 0xb4               180                    r9  0x0                0                      eflags 0x202              [ IF ]
* rcx 0xb0               176                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb0               176                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff719e77040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff719e77040    0x00007ff719e710c9
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `r12` into `rcx`. The number is 176 (in hex `0xb0`). Before, `rcx` held `0x7ffd189765d4`. That old number is gone now. `r12` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x7ffd189765d4` and is now `0xb0`. `rip` was `0x7ff719e714e6` and is now `0x7ff719e714e9`. The instruction is 3 bytes long (`4c 89 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 73, line 127: `call Wait_For`

*wait for its end*

```text
(gdb) x/i $rip
=> 0x7ff719e714e9 <main+58>:    call   0x7ff719e7148f <Wait_For.Wait_For_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff719e7148f     <Wait_For.Wait_For_…
  rbx 0xb4               180                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0xb0               176                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb0               176                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff719e714ee    0x00007ff719e77040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff719e77040
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff719e714ee`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Wait_For`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff719e714e9` and is now `0x7ff719e7148f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `ee 14 e7 19 f7 7f 00 00`. As a number that is `0x7ff719e714ee`.

#### Step 46 of 73, line 91: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff719e7148f <Wait_For.Wait_For_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff719e71490     <Wait_For.Wait_For_…
  rbx 0xb4               180                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0xb0               176                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb0               176                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00000000000000b4    0x00007ff719e714ee
0x5ffe50:    0x00007ff719e77040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe48` becomes `0x5ffe40`. Then the number 180 (in hex `0xb4`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe40`. `rip` was `0x7ff719e7148f` and is now `0x7ff719e71490`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe40`, holds `b4 00 00 00 00 00 00 00`. As a number that is 180 (in hex `0xb4`).

#### Step 47 of 73, line 92: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff719e71490 <Wait_For.Wait_For_Push_Registers+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff719e71494     <Wait_For.Wait_For_…
  rbx 0xb4               180                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0xb0               176                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb0               176                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000000000b4    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x00000000000000b4
0x5ffe40:    0x00000000000000b4    0x00007ff719e714ee
0x5ffe50:    0x00007ff719e77040    0x0000000000000001
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291008 (in hex `0x5ffe40`). The processor calculates 6291008 − 32 = 6290976 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe20`. `rip` was `0x7ff719e71490` and is now `0x7ff719e71494`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 48 of 73, line 93: `mov rbx, rcx`

*keep the name*

```text
(gdb) x/i $rip
=> 0x7ff719e71494 <Wait_For.Wait_For_Push_Registers+5>:    mov    rbx,rcx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff719e71497     <Wait_For.Wait_For_…
* rbx 0xb0               176                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0xb0               176                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb0               176                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000000000b4    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x00000000000000b4
0x5ffe40:    0x00000000000000b4    0x00007ff719e714ee
0x5ffe50:    0x00007ff719e77040    0x0000000000000001
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rcx` into `rbx`. The number is 176 (in hex `0xb0`). Before, `rbx` held 180 (in hex `0xb4`). That old number is gone now. `rcx` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0xb4` and is now `0xb0`. `rip` was `0x7ff719e71494` and is now `0x7ff719e71497`. The instruction is 3 bytes long (`48 89 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 73, line 94: `mov edx, FOREVER`

*wait as long as necessary*

```text
(gdb) x/i $rip
=> 0x7ff719e71497 <Wait_For.Wait_For_Push_Registers+8>:    mov    edx,0xffffffff
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff719e7149c     <Wait_For.Wait_For_…
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0xb0               176                    r10 0x0                0                      cs     0x33               51
* rdx 0xffffffff         4294967295             r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb0               176                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000000000b4    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x00000000000000b4
0x5ffe40:    0x00000000000000b4    0x00007ff719e714ee
0x5ffe50:    0x00007ff719e77040    0x0000000000000001
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `0xffffffff` into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0xffffffff`. `rip` was `0x7ff719e71497` and is now `0x7ff719e7149c`. The instruction is 5 bytes long (`ba ff ff ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 73, line 95: `call WaitForSingleObject`

*wait*

```text
(gdb) x/i $rip
=> 0x7ff719e7149c <Wait_For.Wait_For_Push_Registers+13>:    call   0x7ff719e728c0 <WaitForSingleObject>
(gdb) nexti
[Thread 26172.0x6a08 exited with code 0]
(gdb) info registers
* rax 0x0                0                    * r8  0x5ffd78           6290808              * rip    0x7ff719e714a1     <Wait_For.Wait_For_…
  rbx 0xb0               176                    r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x7ffd18976474     140725016028276        r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb0               176                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000000000b0    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x00000000000000b0
0x5ffe40:    0x00000000000000b4    0x00007ff719e714ee
0x5ffe50:    0x00007ff719e77040    0x0000000000000001
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `WaitForSingleObject`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0xb0` and is now `0x7ffd18976474`. `rdx` was `0xffffffff` and is now `0x0`. `r8` was `0x5ffde8` and is now `0x5ffd78`. `rip` was `0x7ff719e7149c` and is now `0x7ff719e714a1`. The instruction is 5 bytes long (`e8 1f 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 51 of 73, line 96: `mov rcx, rbx`

*load the name*

```text
(gdb) x/i $rip
=> 0x7ff719e714a1 <Wait_For.Wait_For_Push_Registers+18>:    mov    rcx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x5ffd78           6290808              * rip    0x7ff719e714a4     <Wait_For.Wait_For_…
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0xb0               176                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb0               176                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000000000b0    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x00000000000000b0
0x5ffe40:    0x00000000000000b4    0x00007ff719e714ee
0x5ffe50:    0x00007ff719e77040    0x0000000000000001
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rcx`. The number is 176 (in hex `0xb0`). Before, `rcx` held `0x7ffd18976474`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x7ffd18976474` and is now `0xb0`. `rip` was `0x7ff719e714a1` and is now `0x7ff719e714a4`. The instruction is 3 bytes long (`48 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 73, line 97: `call CloseHandle`

*nobody needs it any more*

```text
(gdb) x/i $rip
=> 0x7ff719e714a4 <Wait_For.Wait_For_Push_Registers+21>:    call   0x7ff719e72920 <CloseHandle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x5ffde8           6290920              * rip    0x7ff719e714a9     <Wait_For.Wait_For_…
  rbx 0xb0               176                    r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0x7ffd189765d4     140725016028628        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb0               176                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000000000b0    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x00000000000000b0
0x5ffe40:    0x00000000000000b4    0x00007ff719e714ee
0x5ffe50:    0x00007ff719e77040    0x0000000000000001
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `CloseHandle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0xb0` and is now `0x7ffd189765d4`. `r8` was `0x5ffd78` and is now `0x5ffde8`. `rip` was `0x7ff719e714a4` and is now `0x7ff719e714a9`. The instruction is 5 bytes long (`e8 77 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 53 of 73, line 99: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff719e714a9 <Wait_For.Wait_For_Pop_Registers>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff719e714ad     <Wait_For.Wait_For_…
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189765d4     140725016028628        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb0               176                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00000000000000b4    0x00007ff719e714ee
0x5ffe50:    0x00007ff719e77040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 + 32 = 6291008 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe40`. `rip` was `0x7ff719e714a9` and is now `0x7ff719e714ad`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 54 of 73, line 100: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff719e714ad <Wait_For.Wait_For_Pop_Registers+4>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff719e714ae     <Wait_For.Wait_For_…
* rbx 0xb4               180                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189765d4     140725016028628        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb0               176                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff719e714ee    0x00007ff719e77040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff719e77040
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: 180 (in hex `0xb4`). Then `rsp` becomes 8 larger: `0x5ffe40` becomes `0x5ffe48`.
- **Registers:**  `rbx` was `0xb0` and is now `0xb4`. `rsp` was `0x5ffe40` and is now `0x5ffe48`. `rip` was `0x7ff719e714ad` and is now `0x7ff719e714ae`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe40`. There stood `b4 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 55 of 73, line 101: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff719e714ae <Wait_For.Wait_For_Pop_Registers+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff719e714ee     <main+63>
  rbx 0xb4               180                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189765d4     140725016028628        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb0               176                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff719e77040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff719e77040    0x00007ff719e710c9
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff719e714ee`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff719e714ae` and is now `0x7ff719e714ee`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `ee 14 e7 19 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 56 of 73, line 128: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff719e714ee <main+63>:    lea    rcx,[rip+0x1b0f]        # 0x7ff719e73004 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff719e714f5     <main+70>
  rbx 0xb4               180                    r9  0x0                0                      eflags 0x202              [ IF ]
* rcx 0x7ff719e73004     140699268231172        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb0               176                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff719e77040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff719e77040    0x00007ff719e710c9
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff719e73004` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x7ffd189765d4` and is now `0x7ff719e73004`. `rip` was `0x7ff719e714ee` and is now `0x7ff719e714f5`. The instruction is 7 bytes long (`48 8d 0d 0f 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 73, line 129: `mov edx, [Counter]`

*load the counter*

```text
(gdb) x/i $rip
=> 0x7ff719e714f5 <main+70>:    mov    edx,DWORD PTR [rip+0x1b05]        # 0x7ff719e73000 <__data_start__>
(gdb) x/4xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x80    0x84    0x1e    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff719e714fb     <main+76>
  rbx 0xb4               180                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ff719e73004     140699268231172        r10 0x0                0                      cs     0x33               51
* rdx 0x1e8480           2000000                r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb0               176                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff719e77040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff719e77040    0x00007ff719e710c9
(gdb) x/4xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x80    0x84    0x1e    0x00
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff719e73000`. That is the place that we call `Counter`. It copies 4 bytes from the memory at `[Counter]` into `edx`. The number is 2000000 (in hex `0x1e8480`). Before, `edx` held `0`. That old number is gone now. The memory at `[Counter]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x1e8480`. `rip` was `0x7ff719e714f5` and is now `0x7ff719e714fb`. The instruction is 6 bytes long (`8b 15 05 1b 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff719e73000` (`Counter`): `80 84 1e 00`. The lowest byte stands first. Reading does not change them. As a number that is 2000000 (in hex `0x1e8480`).

#### Step 58 of 73, line 130: `mov r8d, 2*ROUNDS`

*load the right number*

```text
(gdb) x/i $rip
=> 0x7ff719e714fb <main+76>:    mov    r8d,0x1e8480
(gdb) stepi
(gdb) info registers
  rax 0x1                1                    * r8  0x1e8480           2000000              * rip    0x7ff719e71501     <main+82>
  rbx 0xb4               180                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ff719e73004     140699268231172        r10 0x0                0                      cs     0x33               51
  rdx 0x1e8480           2000000                r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb0               176                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff719e77040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff719e77040    0x00007ff719e710c9
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 2000000 (in hex `0x1e8480`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0x5ffde8`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x5ffde8` and is now `0x1e8480`. `rip` was `0x7ff719e714fb` and is now `0x7ff719e71501`. The instruction is 6 bytes long (`41 b8 80 84 1e 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 73, line 131: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff719e71501 <main+82>:    call   0x7ff719e72660 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x1b               27                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff719e71506     <main.main_Pop_Regi…
  rbx 0xb4               180                  * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa69           6290025                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xb0               176                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff719e77040    0x00000000001e8480
0x5ffe60:    0x00000000001e8480    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff719e77040    0x00007ff719e710c9
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 27 (in hex `0x1b`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x1b`. `rcx` was `0x7ff719e73004` and is now `0x5ffda0`. `rdx` was `0x1e8480` and is now `0x10000`. `r8` was `0x1e8480` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x2042`. `r10` was `0x0` and is now `0x5ffa69`. `r11` was `0x246` and is now `0x5ffca0`. `rip` was `0x7ff719e71501` and is now `0x7ff719e71506`. The instruction is 5 bytes long (`e8 5a 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 60 of 73, line 133: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff719e71506 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff719e71508     <main.main_Pop_Regi…
  rbx 0xb4               180                    r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa69           6290025                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xb0               176                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff719e77040    0x00000000001e8480
0x5ffe60:    0x00000000001e8480    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff719e77040    0x00007ff719e710c9
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 27 (in hex `0x1b`).
- **Registers:**  `rax` was `0x1b` and is now `0x0`. `rip` was `0x7ff719e71506` and is now `0x7ff719e71508`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 73, line 134: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff719e71508 <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff719e7150c     <main.main_Pop_Regi…
  rbx 0xb4               180                    r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa69           6290025                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xb0               176                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff719e77040
0x5ffe88:    0x00007ff719e710c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff719e71510    0x00000000005ffedc
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 40 = 6291064 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe78`. `rip` was `0x7ff719e71508` and is now `0x7ff719e7150c`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 62 of 73, line 135: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff719e7150c <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff719e7150e     <main.main_Pop_Regi…
  rbx 0xb4               180                    r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa69           6290025                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff719e77040    0x00007ff719e710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff719e71510
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe78` becomes `0x5ffe80`.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe80`. `r12` was `0xb0` and is now `0x1`. `rip` was `0x7ff719e7150c` and is now `0x7ff719e7150e`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe78`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 63 of 73, line 136: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff719e7150e <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff719e7150f     <main.main_Pop_Regi…
* rbx 0x7ff719e77040     140699268247616        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa69           6290025                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff719e710c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff719e71510    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff719e77040`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0xb4` and is now `0x7ff719e77040`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff719e7150e` and is now `0x7ff719e7150f`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `40 70 e7 19 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 64 of 73, line 137: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff719e7150f <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff719e710c9     <__tmainCRTStartup+…
  rbx 0x7ff719e77040     140699268247616        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa69           6290025                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x67bdb0           6798768                es     0x2b               43
  rbp 0x7ff719e77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x6787d0           6784976                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff719e71510
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x80    0x84    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff719e710c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff719e7150f` and is now `0x7ff719e710c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 e7 19 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**Once more from the start.** Some lines run only when somebody else calls them, for example the system. Start the program again, and answer `y` if `gdb` asks. It stops at `main`. Then let it run to such a line:

```powershell
(gdb) run
(gdb) tbreak *main-95
(gdb) continue
```

#### Step 65 of 73, line 50: `mov r10d, ROUNDS`

*load the rounds*

```text
(gdb) x/i $rip
=> 0x7ff719e71450 <Work.Work_Start>:    mov    r10d,0xf4240
(gdb) stepi
(gdb) info registers
  rax 0x7ff719e71450     140699268224080        r8  0x1                1                    * rip    0x7ff719e71456     <Work.Work_Next>
  rbx 0x0                0                      r9  0x7ff719e71450     140699268224080        eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                    * r10 0xf4240            1000000                cs     0x33               51
  rdx 0x7ff719e71450     140699268224080        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xe7ff58           0xe7ff58               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xe7ff58:    0x00007ffd17d5dda7    0x0000000000000000
0xe7ff68:    0x0000000000000000    0x0000000000000000
0xe7ff78:    0x0000000000000000    0x0000000000000000
0xe7ff88:    0x00007ffd188d9c6c    0x0000000000000000
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 1000000 (in hex `0xf4240`) into `r10d`. That fills 4 bytes. Before, `r10d` held `0`. That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x0` and is now `0xf4240`. `rip` was `0x7ff719e71450` and is now `0x7ff719e71456`. The instruction is 6 bytes long (`41 ba 40 42 0f 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 73, line 52: `lock inc dword [Counter]`

*add 1 in one single step*

```text
(gdb) x/i $rip
=> 0x7ff719e71456 <Work.Work_Next>:    lock inc DWORD PTR [rip+0x1ba3]        # 0x7ff719e73000 <__data_start__>
(gdb) x/4xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff719e71450     140699268224080        r8  0x1                1                    * rip    0x7ff719e7145d     <Work.Work_Next+7>
  rbx 0x0                0                      r9  0x7ff719e71450     140699268224080      * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xf4240            1000000                cs     0x33               51
  rdx 0x7ff719e71450     140699268224080        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xe7ff58           0xe7ff58               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xe7ff58:    0x00007ffd17d5dda7    0x0000000000000000
0xe7ff68:    0x0000000000000000    0x0000000000000000
0xe7ff78:    0x0000000000000000    0x0000000000000000
0xe7ff88:    0x00007ffd188d9c6c    0x0000000000000000
(gdb) x/4xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x01    0x00    0x00    0x00
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x01    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff719e73000`. That is the place that we call `Counter`. `lock` keeps all other threads away from this place in memory for one instruction. The memory at `[Counter]` held `0`, and now it holds `1`.
- **Registers:**  `rip` was `0x7ff719e71456` and is now `0x7ff719e7145d`. The instruction is 7 bytes long (`f0 ff 05 a3 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** Changed: `PF` was 1 and is now 0, `ZF` was 1 and is now 0. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff719e73000` (`Counter`) were `00 00 00 00` and are now `01 00 00 00`. The lowest byte stands first. As a number that is `1`.

#### Step 67 of 73, line 53: `dec r10d`

*one round less*

```text
(gdb) x/i $rip
=> 0x7ff719e7145d <Work.Work_Next+7>:    dec    r10d
(gdb) stepi
(gdb) info registers
  rax 0x7ff719e71450     140699268224080        r8  0x1                1                    * rip    0x7ff719e71460     <Work.Work_Next+10>
  rbx 0x0                0                      r9  0x7ff719e71450     140699268224080      * eflags 0x216              [ PF AF IF ]
  rcx 0x1                1                    * r10 0xf423f            999999                 cs     0x33               51
  rdx 0x7ff719e71450     140699268224080        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xe7ff58           0xe7ff58               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xe7ff58:    0x00007ffd17d5dda7    0x0000000000000000
0xe7ff68:    0x0000000000000000    0x0000000000000000
0xe7ff78:    0x0000000000000000    0x0000000000000000
0xe7ff88:    0x00007ffd188d9c6c    0x0000000000000000
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x01    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `r10d` held 1000000 (in hex `0xf4240`). `dec` subtracts 1, and now it holds 999999 (in hex `0xf423f`).
- **Registers:**  `r10` was `0xf4240` and is now `0xf423f`. `rip` was `0x7ff719e7145d` and is now `0x7ff719e71460`. The instruction is 3 bytes long (`41 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 73, line 54: `jnz .Work_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff719e71460 <Work.Work_Next+10>:    jne    0x7ff719e71456 <Work.Work_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff719e71450     140699268224080        r8  0x1                1                    * rip    0x7ff719e71456     <Work.Work_Next>
  rbx 0x0                0                      r9  0x7ff719e71450     140699268224080        eflags 0x216              [ PF AF IF ]
  rcx 0x1                1                      r10 0xf423f            999999                 cs     0x33               51
  rdx 0x7ff719e71450     140699268224080        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xe7ff58           0xe7ff58               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xe7ff58:    0x00007ffd17d5dda7    0x0000000000000000
0xe7ff68:    0x0000000000000000    0x0000000000000000
0xe7ff78:    0x0000000000000000    0x0000000000000000
0xe7ff88:    0x00007ffd188d9c6c    0x0000000000000000
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x01    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Work_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff719e71460` and is now `0x7ff719e71456`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 73, line 52: `lock inc dword [Counter]`

*add 1 in one single step*

```text
(gdb) x/i $rip
=> 0x7ff719e71456 <Work.Work_Next>:    lock inc DWORD PTR [rip+0x1ba3]        # 0x7ff719e73000 <__data_start__>
(gdb) x/4xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff719e71450     140699268224080        r8  0x1                1                    * rip    0x7ff719e7145d     <Work.Work_Next+7>
  rbx 0x0                0                      r9  0x7ff719e71450     140699268224080      * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xf423f            999999                 cs     0x33               51
  rdx 0x7ff719e71450     140699268224080        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xe7ff58           0xe7ff58               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xe7ff58:    0x00007ffd17d5dda7    0x0000000000000000
0xe7ff68:    0x0000000000000000    0x0000000000000000
0xe7ff78:    0x0000000000000000    0x0000000000000000
0xe7ff88:    0x00007ffd188d9c6c    0x0000000000000000
(gdb) x/4xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x02    0x00    0x00    0x00
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x02    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff719e73000`. That is the place that we call `Counter`. `lock` keeps all other threads away from this place in memory for one instruction. The memory at `[Counter]` held `1`, and now it holds `2`.
- **Registers:**  `rip` was `0x7ff719e71456` and is now `0x7ff719e7145d`. The instruction is 7 bytes long (`f0 ff 05 a3 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** Changed: `PF` was 1 and is now 0. Now: `CF=0` **`PF=0`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff719e73000` (`Counter`) were `01 00 00 00` and are now `02 00 00 00`. The lowest byte stands first. As a number that is `2`.

#### Step 70 of 73, line 53: `dec r10d`

*one round less*

```text
(gdb) x/i $rip
=> 0x7ff719e7145d <Work.Work_Next+7>:    dec    r10d
(gdb) stepi
(gdb) info registers
  rax 0x7ff719e71450     140699268224080        r8  0x1                1                    * rip    0x7ff719e71460     <Work.Work_Next+10>
  rbx 0x0                0                      r9  0x7ff719e71450     140699268224080        eflags 0x202              [ IF ]
  rcx 0x1                1                    * r10 0xf423e            999998                 cs     0x33               51
  rdx 0x7ff719e71450     140699268224080        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xe7ff58           0xe7ff58               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xe7ff58:    0x00007ffd17d5dda7    0x0000000000000000
0xe7ff68:    0x0000000000000000    0x0000000000000000
0xe7ff78:    0x0000000000000000    0x0000000000000000
0xe7ff88:    0x00007ffd188d9c6c    0x0000000000000000
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x02    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `r10d` held 999999 (in hex `0xf423f`). `dec` subtracts 1, and now it holds 999998 (in hex `0xf423e`).
- **Registers:**  `r10` was `0xf423f` and is now `0xf423e`. `rip` was `0x7ff719e7145d` and is now `0x7ff719e71460`. The instruction is 3 bytes long (`41 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 73, line 54: `jnz .Work_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff719e71460 <Work.Work_Next+10>:    jne    0x7ff719e71456 <Work.Work_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff719e71450     140699268224080        r8  0x1                1                    * rip    0x7ff719e71456     <Work.Work_Next>
  rbx 0x0                0                      r9  0x7ff719e71450     140699268224080        eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xf423e            999998                 cs     0x33               51
  rdx 0x7ff719e71450     140699268224080        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xe7ff58           0xe7ff58               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xe7ff58:    0x00007ffd17d5dda7    0x0000000000000000
0xe7ff68:    0x0000000000000000    0x0000000000000000
0xe7ff78:    0x0000000000000000    0x0000000000000000
0xe7ff88:    0x00007ffd188d9c6c    0x0000000000000000
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x02    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Work_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff719e71460` and is now `0x7ff719e71456`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```powershell
(gdb) tbreak *main-77
(gdb) continue
```

#### Step 72 of 73, line 55: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff719e71462 <Work.Work_Next+12>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x1                1                    * rip    0x7ff719e71464     <Work.Work_Next+14>
  rbx 0x0                0                      r9  0x7ff719e71450     140699268224080        eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x0                0                      cs     0x33               51
  rdx 0x7ff719e71450     140699268224080        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xe7ff58           0xe7ff58               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xe7ff58:    0x00007ffd17d5dda7    0x0000000000000000
0xe7ff68:    0x0000000000000000    0x0000000000000000
0xe7ff78:    0x0000000000000000    0x0000000000000000
0xe7ff88:    0x00007ffd188d9c6c    0x0000000000000000
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0x7a    0x7d    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 434574416 (in hex `0x19e71450`).
- **Registers:**  `rax` was `0x7ff719e71450` and is now `0x0`. `rip` was `0x7ff719e71462` and is now `0x7ff719e71464`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 73, line 56: `ret`

*the thread ends here*

```text
(gdb) x/i $rip
=> 0x7ff719e71464 <Work.Work_Next+14>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x1                1                    * rip    0x7ffd17d5dda7     <KERNEL32!BaseThrea…
  rbx 0x0                0                      r9  0x7ff719e71450     140699268224080        eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x0                0                      cs     0x33               51
  rdx 0x7ff719e71450     140699268224080        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
* rsp 0xe7ff60           0xe7ff60               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xe7ff60:    0x0000000000000000    0x0000000000000000
0xe7ff70:    0x0000000000000000    0x0000000000000000
0xe7ff80:    0x0000000000000000    0x00007ffd188d9c6c
0xe7ff90:    0x0000000000000000    0x0000000000000000
(gdb) x/22xb 0x7ff719e73000
0x7ff719e73000 <__data_start__>:    0xa8    0x81    0x1e    0x00    0x63    0x6f    0x75    0x6e
0x7ff719e73008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff719e73010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffd17d5dda7`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0xe7ff58` and is now `0xe7ff60`. `rip` was `0x7ff719e71464` and is now `0x7ffd17d5dda7`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0xe7ff58`. There stood `a7 dd d5 17 fd 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

---

## `lost.asm`: the source code

```nasm
;
; FILE: lost.asm
;
; DESCRIPTION:
; Two threads count, and some steps get lost.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern CloseHandle                                              ; closes a file
extern CreateThread                                             ; starts a thread
extern printf                                                   ; writes text on the screen
extern WaitForSingleObject                                      ; waits for a thread

global main                                                     ; let the linker see main

ROUNDS                        equ 1000000                       ; how often each thread counts
FOREVER                       equ -1                            ; wait without a limit

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Counter:
  dd        0                                                   ; both threads count here
Text:
  db        "counted %d of %d", 10, 0                           ; line for the result

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds 1 to the counter a million times.
;
; @details Loading, adding and storing are three steps.
;
; @param   rcx  a number that it does not need
; @retval  eax  0
;
Work:
.Work_Start:
  mov       r10d, ROUNDS                                        ; load the rounds
.Work_Next:
  mov       eax, [Counter]                                      ; load the counter
  inc       eax                                                 ; add 1
  mov       [Counter], eax                                      ; store the counter
  dec       r10d                                                ; one round less
  jnz       .Work_Next                                          ; repeat for all
  xor       eax, eax                                            ; load 0, all is well
  ret                                                           ; the thread ends here

;
; @brief   Starts a function as a thread of its own.
;
; @details It returns at once. Both run at the same time now.
;
; @param   rcx  address of the function
; @param   rdx  a number for it
; @retval  rax  name of the thread
;
Start_Thread:
.Start_Thread_Push_Registers:
  sub       rsp, 56                                             ; 32 bytes, places 5 and 6, 8 more
  mov       r8, rcx                                             ; place 3: the function
  mov       r9, rdx                                             ; place 4: the number for it
  xor       ecx, ecx                                            ; place 1: nothing special
  xor       edx, edx                                            ; place 2: normal size of the stack
  mov       qword [rsp+32], 0                                   ; place 5: start at once
  mov       qword [rsp+40], 0                                   ; place 6: no second name
  call      CreateThread                                        ; ask Windows
.Start_Thread_Pop_Registers:
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Waits until a thread is at its end.
;
; @details While it waits, it needs no time of the processor.
;
; @param   rcx  name of the thread
; @retval  None
;
Wait_For:
.Wait_For_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the name
  mov       edx, FOREVER                                        ; wait as long as necessary
  call      WaitForSingleObject                                 ; wait
  mov       rcx, rbx                                            ; load the name
  call      CloseHandle                                         ; nobody needs it any more
.Wait_For_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Lets two threads count to the same place.
;
; @details The result is different each time.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Work]                                         ; load address of the function
  mov       edx, 0                                              ; load the number for it
  call      Start_Thread                                        ; start the first one
  mov       rbx, rax                                            ; keep its name
  lea       rcx, [Work]                                         ; load address of the function
  mov       edx, 1                                              ; load the number for it
  call      Start_Thread                                        ; start the second one
  mov       r12, rax                                            ; keep its name
  mov       rcx, rbx                                            ; load the first name
  call      Wait_For                                            ; wait for its end
  mov       rcx, r12                                            ; load the second name
  call      Wait_For                                            ; wait for its end
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, [Counter]                                      ; load the counter
  mov       r8d, 2*ROUNDS                                       ; load the right number
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                        | **What it does**                                             |
| -------- | ------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                   | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern CloseHandle`            | `CloseHandle` is not in this file. The linker finds it in a library. |
| 15       | `extern CreateThread`           | `CreateThread` is not in this file. The linker finds it in a library. |
| 16       | `extern printf`                 | `printf` is not in this file. The linker finds it in a library. |
| 17       | `extern WaitForSingleObject`    | `WaitForSingleObject` is not in this file. The linker finds it in a library. |
| 19       | `global main`                   | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 21       | `ROUNDS equ 1000000`            | It gives a number a name: `ROUNDS` means `1000000` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 22       | `FOREVER equ -1`                | It gives a number a name: `FOREVER` means `-1` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 28       | `section .data`                 | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 29       | `Counter:`                      | A name for the memory that follows. In the code, `Counter` is the address of its first byte, and `[Counter]` is what lies there. |
| 30       | `dd 0`                          | It writes a number into memory. `dd` means 4 bytes for each number. |
| 31       | `Text:`                         | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 32       | `db "counted %d of %d", 10, 0`  | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 38       | `section .text`                 | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 48       | `Work:`                         | The function `Work` begins here. What it does: Adds 1 to the counter a million times. |
| 49       | `.Work_Start:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Work_Start`. |
| 50       | `mov r10d, ROUNDS`              | It puts the number `ROUNDS` (that is 1000000) into `r10d`. The old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 51       | `.Work_Next:`                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Work_Next`. |
| 52       | `mov eax, [Counter]`            | It goes to the memory at the place that is called `Counter`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 53       | `inc eax`                       | It adds 1 to `eax` (4 bytes). Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 54       | `mov [Counter], eax`            | It copies the number in `eax` into the memory at the place that is called `Counter` (4 bytes). The old number there is gone. No flag changes. |
| 55       | `dec r10d`                      | It subtracts 1 from `r10d` (4 bytes). Writing to `r10d` sets the upper half of `r10` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 56       | `jnz .Work_Next`                | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Work_Next`. If no, it simply goes on with the next line. |
| 57       | `xor eax, eax`                  | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 58       | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 69       | `Start_Thread:`                 | The function `Start_Thread` begins here. What it does: Starts a function as a thread of its own. |
| 70       | `.Start_Thread_Push_Registers:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Start_Thread_Push_Registers`. |
| 71       | `sub rsp, 56`                   | It makes `rsp` 56 smaller. That takes 56 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 72       | `mov r8, rcx`                   | It copies the number in `rcx` into `r8`. `rcx` keeps its number, the old number in `r8` is gone. No flag changes. |
| 73       | `mov r9, rdx`                   | It copies the number in `rdx` into `r9`. `rdx` keeps its number, the old number in `r9` is gone. No flag changes. |
| 74       | `xor ecx, ecx`                  | It compares `ecx` with itself, bit by bit. Equal bits give 0, so `ecx` becomes 0. This is the short way to write 0 into a register. Writing to `ecx` sets the upper half of `rcx` to 0. ZF becomes 1. |
| 75       | `xor edx, edx`                  | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 76       | `mov qword [rsp+32], 0`         | It copies the number 0 into the memory at the address in `rsp` plus 32 (8 bytes). The old number there is gone. No flag changes. |
| 77       | `mov qword [rsp+40], 0`         | It copies the number 0 into the memory at the address in `rsp` plus 40 (8 bytes). The old number there is gone. No flag changes. |
| 78       | `call CreateThread`             | It calls the function `CreateThread`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `CreateThread`. When `CreateThread` is done, its `ret` comes back to the next line. What `CreateThread` does: starts a thread. |
| 79       | `.Start_Thread_Pop_Registers:`  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Start_Thread_Pop_Registers`. |
| 80       | `add rsp, 56`                   | It adds 56 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 81       | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 91       | `Wait_For:`                     | The function `Wait_For` begins here. What it does: Waits until a thread is at its end. |
| 92       | `.Wait_For_Push_Registers:`     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Wait_For_Push_Registers`. |
| 93       | `push rbx`                      | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 94       | `sub rsp, 32`                   | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 95       | `mov rbx, rcx`                  | It copies the number in `rcx` into `rbx`. `rcx` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 96       | `mov edx, FOREVER`              | It puts the number `FOREVER` (that is -1) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 97       | `call WaitForSingleObject`      | It calls the function `WaitForSingleObject`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `WaitForSingleObject`. When `WaitForSingleObject` is done, its `ret` comes back to the next line. What `WaitForSingleObject` does: waits for a thread. |
| 98       | `mov rcx, rbx`                  | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 99       | `call CloseHandle`              | It calls the function `CloseHandle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `CloseHandle`. When `CloseHandle` is done, its `ret` comes back to the next line. What `CloseHandle` does: closes a file. |
| 100      | `.Wait_For_Pop_Registers:`      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Wait_For_Pop_Registers`. |
| 101      | `add rsp, 32`                   | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 102      | `pop rbx`                       | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 103      | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 113      | `main:`                         | The function `main` begins here. What it does: Lets two threads count to the same place. |
| 114      | `.main_Push_Registers:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 115      | `push rbx`                      | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 116      | `push r12`                      | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 117      | `sub rsp, 40`                   | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 118      | `lea rcx, [Work]`               | It works out the address of `Work` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 119      | `mov edx, 0`                    | It puts the number 0 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 120      | `call Start_Thread`             | It calls the function `Start_Thread`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Thread`. When `Start_Thread` is done, its `ret` comes back to the next line. What `Start_Thread` does: Starts a function as a thread of its own. |
| 121      | `mov rbx, rax`                  | It copies the number in `rax` into `rbx`. `rax` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 122      | `lea rcx, [Work]`               | It works out the address of `Work` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 123      | `mov edx, 1`                    | It puts the number 1 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 124      | `call Start_Thread`             | It calls the function `Start_Thread`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Thread`. When `Start_Thread` is done, its `ret` comes back to the next line. What `Start_Thread` does: Starts a function as a thread of its own. |
| 125      | `mov r12, rax`                  | It copies the number in `rax` into `r12`. `rax` keeps its number, the old number in `r12` is gone. No flag changes. |
| 126      | `mov rcx, rbx`                  | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 127      | `call Wait_For`                 | It calls the function `Wait_For`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Wait_For`. When `Wait_For` is done, its `ret` comes back to the next line. What `Wait_For` does: Waits until a thread is at its end. |
| 128      | `mov rcx, r12`                  | It copies the number in `r12` into `rcx`. `r12` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 129      | `call Wait_For`                 | It calls the function `Wait_For`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Wait_For`. When `Wait_For` is done, its `ret` comes back to the next line. What `Wait_For` does: Waits until a thread is at its end. |
| 130      | `lea rcx, [Text]`               | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 131      | `mov edx, [Counter]`            | It goes to the memory at the place that is called `Counter`, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 132      | `mov r8d, 2*ROUNDS`             | It puts the number `2*ROUNDS` into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 133      | `call printf`                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 134      | `.main_Pop_Registers:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 135      | `xor eax, eax`                  | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 136      | `add rsp, 40`                   | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 137      | `pop r12`                       | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 138      | `pop rbx`                       | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 139      | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `lost` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK063
PS> nasm -f win64 lost.asm
PS> gcc lost.obj -o lost.exe
PS> gdb -q .\lost.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6ce1a14b6 in main ()
(gdb) x/i $rip
=> 0x7ff6ce1a14b6 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 63 lost
```

> **This program has more than one thread.** While you do one step, the other thread works, too, and the system decides who comes first. So your steps can come in another order than ours, and a loop that waits can turn more often or less often. That is not a mistake. It is exactly what this lesson is about. Go by the line that `x/i $rip` shows, and find its words in the steps of the book.

#### Step 1 of 77, line 115: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a14b6 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6ce1a7170     140697996521840        r8  0x64be40           6602304              * rip    0x7ff6ce1a14b7     <main+1>
  rbx 0x7ff6ce1a7040     140697996521536        r9  0x64d028           6606888                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xf0826e0432be     264442982183614        cs     0x33               51
  rdx 0x6487f0           6588400                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff6ce1a7040    0x00007ff6ce1a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6ce1a1520
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff6ce1a7040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff6ce1a14b6` and is now `0x7ff6ce1a14b7`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 1a ce f6 7f 00 00`. As a number that is `0x7ff6ce1a7040`.

#### Step 2 of 77, line 116: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a14b7 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff6ce1a7170     140697996521840        r8  0x64be40           6602304              * rip    0x7ff6ce1a14b9     <main+3>
  rbx 0x7ff6ce1a7040     140697996521536        r9  0x64d028           6606888                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xf0826e0432be     264442982183614        cs     0x33               51
  rdx 0x6487f0           6588400                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff6ce1a7040
0x5ffe88:    0x00007ff6ce1a10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6ce1a1520    0x00000000005ffedc
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff6ce1a14b7` and is now `0x7ff6ce1a14b9`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 77, line 117: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a14b9 <main+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff6ce1a7170     140697996521840        r8  0x64be40           6602304              * rip    0x7ff6ce1a14bd     <main+7>
  rbx 0x7ff6ce1a7040     140697996521536        r9  0x64d028           6606888                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xf0826e0432be     264442982183614        cs     0x33               51
  rdx 0x6487f0           6588400                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6ce1a7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6ce1a7040    0x00007ff6ce1a10c9
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291064 (in hex `0x5ffe78`). The processor calculates 6291064 − 40 = 6291024 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe50`. `rip` was `0x7ff6ce1a14b9` and is now `0x7ff6ce1a14bd`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 77, line 118: `lea rcx, [Work]`

*load address of the function*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a14bd <main+7>:    lea    rcx,[rip+0xffffffffffffff8c]        # 0x7ff6ce1a1450 <Work.Work_Start>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6ce1a7170     140697996521840        r8  0x64be40           6602304              * rip    0x7ff6ce1a14c4     <main+14>
  rbx 0x7ff6ce1a7040     140697996521536        r9  0x64d028           6606888                eflags 0x206              [ PF IF ]
* rcx 0x7ff6ce1a1450     140697996498000        r10 0xf0826e0432be     264442982183614        cs     0x33               51
  rdx 0x6487f0           6588400                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6ce1a7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6ce1a7040    0x00007ff6ce1a10c9
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6ce1a1450` goes into `rcx`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff6ce1a1450`. `rip` was `0x7ff6ce1a14bd` and is now `0x7ff6ce1a14c4`. The instruction is 7 bytes long (`48 8d 0d 8c ff ff ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 77, line 119: `mov edx, 0`

*load the number for it*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a14c4 <main+14>:    mov    edx,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7ff6ce1a7170     140697996521840        r8  0x64be40           6602304              * rip    0x7ff6ce1a14c9     <main+19>
  rbx 0x7ff6ce1a7040     140697996521536        r9  0x64d028           6606888                eflags 0x206              [ PF IF ]
  rcx 0x7ff6ce1a1450     140697996498000        r10 0xf0826e0432be     264442982183614        cs     0x33               51
* rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6ce1a7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6ce1a7040    0x00007ff6ce1a10c9
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `0` into `edx`. That fills 4 bytes. Before, `edx` held `0x6487f0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x6487f0` and is now `0x0`. `rip` was `0x7ff6ce1a14c4` and is now `0x7ff6ce1a14c9`. The instruction is 5 bytes long (`ba 00 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 77, line 120: `call Start_Thread`

*start the first one*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a14c9 <main+19>:    call   0x7ff6ce1a146c <Start_Thread.Start_Thread_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6ce1a7170     140697996521840        r8  0x64be40           6602304              * rip    0x7ff6ce1a146c     <Start_Thread.Start…
  rbx 0x7ff6ce1a7040     140697996521536        r9  0x64d028           6606888                eflags 0x206              [ PF IF ]
  rcx 0x7ff6ce1a1450     140697996498000        r10 0xf0826e0432be     264442982183614        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff6ce1a14ce    0x00007ff6ce1a7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff6ce1a7040
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6ce1a14ce`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Start_Thread`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff6ce1a14c9` and is now `0x7ff6ce1a146c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `ce 14 1a ce f6 7f 00 00`. As a number that is `0x7ff6ce1a14ce`.

#### Step 7 of 77, line 71: `sub rsp, 56`

*32 bytes, places 5 and 6, 8 more*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a146c <Start_Thread.Start_Thread_Push_Registers>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x7ff6ce1a7170     140697996521840        r8  0x64be40           6602304              * rip    0x7ff6ce1a1470     <Start_Thread.Start…
  rbx 0x7ff6ce1a7040     140697996521536        r9  0x64d028           6606888              * eflags 0x202              [ IF ]
  rcx 0x7ff6ce1a1450     140697996498000        r10 0xf0826e0432be     264442982183614        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe10           0x5ffe10               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff6ce1a7048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000002d    0x00007ff6ce1a14ce
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291016 (in hex `0x5ffe48`). The processor calculates 6291016 − 56 = 6290960 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe10`. `rip` was `0x7ff6ce1a146c` and is now `0x7ff6ce1a1470`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 8 of 77, line 72: `mov r8, rcx`

*place 3: the function*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a1470 <Start_Thread.Start_Thread_Push_Registers+4>:    mov    r8,rcx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6ce1a7170     140697996521840      * r8  0x7ff6ce1a1450     140697996498000      * rip    0x7ff6ce1a1473     <Start_Thread.Start…
  rbx 0x7ff6ce1a7040     140697996521536        r9  0x64d028           6606888                eflags 0x202              [ IF ]
  rcx 0x7ff6ce1a1450     140697996498000        r10 0xf0826e0432be     264442982183614        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff6ce1a7048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000002d    0x00007ff6ce1a14ce
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rcx` into `r8`. The number is `0x7ff6ce1a1450`. Before, `r8` held `0x64be40`. That old number is gone now. `rcx` still holds its number, because `mov` only copies.
- **Registers:**  `r8` was `0x64be40` and is now `0x7ff6ce1a1450`. `rip` was `0x7ff6ce1a1470` and is now `0x7ff6ce1a1473`. The instruction is 3 bytes long (`49 89 c8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 77, line 73: `mov r9, rdx`

*place 4: the number for it*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a1473 <Start_Thread.Start_Thread_Push_Registers+7>:    mov    r9,rdx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6ce1a7170     140697996521840        r8  0x7ff6ce1a1450     140697996498000      * rip    0x7ff6ce1a1476     <Start_Thread.Start…
  rbx 0x7ff6ce1a7040     140697996521536      * r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ff6ce1a1450     140697996498000        r10 0xf0826e0432be     264442982183614        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff6ce1a7048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000002d    0x00007ff6ce1a14ce
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rdx` into `r9`. The number is `0`. Before, `r9` held `0x64d028`. That old number is gone now. `rdx` still holds its number, because `mov` only copies.
- **Registers:**  `r9` was `0x64d028` and is now `0x0`. `rip` was `0x7ff6ce1a1473` and is now `0x7ff6ce1a1476`. The instruction is 3 bytes long (`49 89 d1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 77, line 74: `xor ecx, ecx`

*place 1: nothing special*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a1476 <Start_Thread.Start_Thread_Push_Registers+10>:    xor    ecx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6ce1a7170     140697996521840        r8  0x7ff6ce1a1450     140697996498000      * rip    0x7ff6ce1a1478     <Start_Thread.Start…
  rbx 0x7ff6ce1a7040     140697996521536        r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
* rcx 0x0                0                      r10 0xf0826e0432be     264442982183614        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff6ce1a7048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000002d    0x00007ff6ce1a14ce
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ecx`. Before, it held `0xce1a1450` (with a sign that is -837151664).
- **Registers:**  `rcx` was `0x7ff6ce1a1450` and is now `0x0`. `rip` was `0x7ff6ce1a1476` and is now `0x7ff6ce1a1478`. The instruction is 2 bytes long (`31 c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 77, line 75: `xor edx, edx`

*place 2: normal size of the stack*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a1478 <Start_Thread.Start_Thread_Push_Registers+12>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6ce1a7170     140697996521840        r8  0x7ff6ce1a1450     140697996498000      * rip    0x7ff6ce1a147a     <Start_Thread.Start…
  rbx 0x7ff6ce1a7040     140697996521536        r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0xf0826e0432be     264442982183614        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff6ce1a7048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000002d    0x00007ff6ce1a14ce
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held `0`.
- **Registers:**  `rip` was `0x7ff6ce1a1478` and is now `0x7ff6ce1a147a`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 77, line 76: `mov qword [rsp+32], 0`

*place 5: start at once*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a147a <Start_Thread.Start_Thread_Push_Registers+14>:    mov    QWORD PTR [rsp+0x20],0x0
(gdb) x/8xb 0x5ffe30
0x5ffe30:    0xc0    0x98    0xfe    0x15    0xfd    0x7f    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff6ce1a7170     140697996521840        r8  0x7ff6ce1a1450     140697996498000      * rip    0x7ff6ce1a1483     <Start_Thread.Start…
  rbx 0x7ff6ce1a7040     140697996521536        r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0xf0826e0432be     264442982183614        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff6ce1a7048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x00000000005ffe90
0x5ffe40:    0x000000000000002d    0x00007ff6ce1a14ce
(gdb) x/8xb 0x5ffe30
0x5ffe30:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6290960 (in hex `0x5ffe10`). It calculates `rsp+0x20` and gets `0x5ffe30`. It puts the number `0` into the memory at `[rsp+32]`. That fills 8 bytes. Before, the memory at `[rsp+32]` held `0x7ffd15fe98c0`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff6ce1a147a` and is now `0x7ff6ce1a1483`. The instruction is 9 bytes long (`48 c7 44 24 20 00 00 00 00`), so the next one begins 9 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe30` were `c0 98 fe 15 fd 7f 00 00` and are now `00 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `0`.

#### Step 13 of 77, line 77: `mov qword [rsp+40], 0`

*place 6: no second name*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a1483 <Start_Thread.Start_Thread_Push_Registers+23>:    mov    QWORD PTR [rsp+0x28],0x0
(gdb) x/8xb 0x5ffe38
0x5ffe38:    0x90    0xfe    0x5f    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff6ce1a7170     140697996521840        r8  0x7ff6ce1a1450     140697996498000      * rip    0x7ff6ce1a148c     <Start_Thread.Start…
  rbx 0x7ff6ce1a7040     140697996521536        r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0xf0826e0432be     264442982183614        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff6ce1a7048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x000000000000002d    0x00007ff6ce1a14ce
(gdb) x/8xb 0x5ffe38
0x5ffe38:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6290960 (in hex `0x5ffe10`). It calculates `rsp+0x28` and gets `0x5ffe38`. It puts the number `0` into the memory at `[rsp+40]`. That fills 8 bytes. Before, the memory at `[rsp+40]` held `0x5ffe90`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff6ce1a1483` and is now `0x7ff6ce1a148c`. The instruction is 9 bytes long (`48 c7 44 24 28 00 00 00 00`), so the next one begins 9 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe38` were `90 fe 5f 00 00 00 00 00` and are now `00 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `0`.

#### Step 14 of 77, line 78: `call CreateThread`

*ask Windows*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a148c <Start_Thread.Start_Thread_Push_Registers+32>:    call   0x7ff6ce1a2918 <CreateThread>
(gdb) nexti
(gdb) info registers
* rax 0xb0               176                  * r8  0x5ff6a8           6289064              * rip    0x7ff6ce1a1491     <Start_Thread.Start…
  rbx 0x7ff6ce1a7040     140697996521536        r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0xb7569bda4f800000 -5235826154832658432 * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff6ce1a7048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x000000000000002d    0x00007ff6ce1a14ce
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `CreateThread`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 176 (in hex `0xb0`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6ce1a7170` and is now `0xb0`. `rcx` was `0x0` and is now `0xb7569bda4f800000`. `r8` was `0x7ff6ce1a1450` and is now `0x5ff6a8`. `r10` was `0xf0826e0432be` and is now `0x0`. `r11` was `0x5ffe88` and is now `0x246`. `rip` was `0x7ff6ce1a148c` and is now `0x7ff6ce1a1491`. The instruction is 5 bytes long (`e8 87 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 15 of 77, line 80: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a1491 <Start_Thread.Start_Thread_Pop_Registers>:    add    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r8  0x5ff6a8           6289064              * rip    0x7ff6ce1a1495     <Start_Thread.Start…
  rbx 0x7ff6ce1a7040     140697996521536        r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0xb7569bda4f800000 -5235826154832658432   r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff6ce1a14ce    0x00007ff6ce1a7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff6ce1a7040
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6290960 (in hex `0x5ffe10`). The processor calculates 6290960 + 56 = 6291016 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe10` and is now `0x5ffe48`. `rip` was `0x7ff6ce1a1491` and is now `0x7ff6ce1a1495`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 16 of 77, line 81: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a1495 <Start_Thread.Start_Thread_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r8  0x5ff6a8           6289064              * rip    0x7ff6ce1a14ce     <main+24>
  rbx 0x7ff6ce1a7040     140697996521536        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0xb7569bda4f800000 -5235826154832658432   r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6ce1a7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6ce1a7040    0x00007ff6ce1a10c9
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6ce1a14ce`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff6ce1a1495` and is now `0x7ff6ce1a14ce`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `ce 14 1a ce f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 17 of 77, line 121: `mov rbx, rax`

*keep its name*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a14ce <main+24>:    mov    rbx,rax
(gdb) stepi
[New Thread 1916.0x3678]
(gdb) info registers
  rax 0xb0               176                    r8  0x5ff6a8           6289064              * rip    0x7ff6ce1a14d1     <main+27>
* rbx 0xb0               176                    r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0xb7569bda4f800000 -5235826154832658432   r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6ce1a7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6ce1a7040    0x00007ff6ce1a10c9
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rax` into `rbx`. The number is 176 (in hex `0xb0`). Before, `rbx` held `0x7ff6ce1a7040`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x7ff6ce1a7040` and is now `0xb0`. `rip` was `0x7ff6ce1a14ce` and is now `0x7ff6ce1a14d1`. The instruction is 3 bytes long (`48 89 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 77, line 122: `lea rcx, [Work]`

*load address of the function*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a14d1 <main+27>:    lea    rcx,[rip+0xffffffffffffff78]        # 0x7ff6ce1a1450 <Work.Work_Start>
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r8  0x5ff6a8           6289064              * rip    0x7ff6ce1a14d8     <main+34>
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff6ce1a1450     140697996498000        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6ce1a7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6ce1a7040    0x00007ff6ce1a10c9
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6ce1a1450` goes into `rcx`.
- **Registers:**  `rcx` was `0xb7569bda4f800000` and is now `0x7ff6ce1a1450`. `rip` was `0x7ff6ce1a14d1` and is now `0x7ff6ce1a14d8`. The instruction is 7 bytes long (`48 8d 0d 78 ff ff ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 77, line 123: `mov edx, 1`

*load the number for it*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a14d8 <main+34>:    mov    edx,0x1
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r8  0x5ff6a8           6289064              * rip    0x7ff6ce1a14dd     <main+39>
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x7ff6ce1a1450     140697996498000        r10 0x0                0                      cs     0x33               51
* rdx 0x1                1                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6ce1a7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6ce1a7040    0x00007ff6ce1a10c9
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `1` into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x1`. `rip` was `0x7ff6ce1a14d8` and is now `0x7ff6ce1a14dd`. The instruction is 5 bytes long (`ba 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 77, line 124: `call Start_Thread`

*start the second one*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a14dd <main+39>:    call   0x7ff6ce1a146c <Start_Thread.Start_Thread_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r8  0x5ff6a8           6289064              * rip    0x7ff6ce1a146c     <Start_Thread.Start…
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x7ff6ce1a1450     140697996498000        r10 0x0                0                      cs     0x33               51
  rdx 0x1                1                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff6ce1a14e2    0x00007ff6ce1a7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff6ce1a7040
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6ce1a14e2`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Start_Thread`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff6ce1a14dd` and is now `0x7ff6ce1a146c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `e2 14 1a ce f6 7f 00 00`. As a number that is `0x7ff6ce1a14e2`.

#### Step 21 of 77, line 71: `sub rsp, 56`

*32 bytes, places 5 and 6, 8 more*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a146c <Start_Thread.Start_Thread_Push_Registers>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r8  0x5ff6a8           6289064              * rip    0x7ff6ce1a1470     <Start_Thread.Start…
  rbx 0xb0               176                    r9  0x0                0                    * eflags 0x202              [ IF ]
  rcx 0x7ff6ce1a1450     140697996498000        r10 0x0                0                      cs     0x33               51
  rdx 0x1                1                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe10           0x5ffe10               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff6ce1a7048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x000000000000002d    0x00007ff6ce1a14e2
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291016 (in hex `0x5ffe48`). The processor calculates 6291016 − 56 = 6290960 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe10`. `rip` was `0x7ff6ce1a146c` and is now `0x7ff6ce1a1470`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 22 of 77, line 72: `mov r8, rcx`

*place 3: the function*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a1470 <Start_Thread.Start_Thread_Push_Registers+4>:    mov    r8,rcx
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                  * r8  0x7ff6ce1a1450     140697996498000      * rip    0x7ff6ce1a1473     <Start_Thread.Start…
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ff6ce1a1450     140697996498000        r10 0x0                0                      cs     0x33               51
  rdx 0x1                1                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff6ce1a7048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x000000000000002d    0x00007ff6ce1a14e2
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rcx` into `r8`. The number is `0x7ff6ce1a1450`. Before, `r8` held `0x5ff6a8`. That old number is gone now. `rcx` still holds its number, because `mov` only copies.
- **Registers:**  `r8` was `0x5ff6a8` and is now `0x7ff6ce1a1450`. `rip` was `0x7ff6ce1a1470` and is now `0x7ff6ce1a1473`. The instruction is 3 bytes long (`49 89 c8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 77, line 73: `mov r9, rdx`

*place 4: the number for it*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a1473 <Start_Thread.Start_Thread_Push_Registers+7>:    mov    r9,rdx
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r8  0x7ff6ce1a1450     140697996498000      * rip    0x7ff6ce1a1476     <Start_Thread.Start…
  rbx 0xb0               176                  * r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x7ff6ce1a1450     140697996498000        r10 0x0                0                      cs     0x33               51
  rdx 0x1                1                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff6ce1a7048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x000000000000002d    0x00007ff6ce1a14e2
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rdx` into `r9`. The number is `1`. Before, `r9` held `0`. That old number is gone now. `rdx` still holds its number, because `mov` only copies.
- **Registers:**  `r9` was `0x0` and is now `0x1`. `rip` was `0x7ff6ce1a1473` and is now `0x7ff6ce1a1476`. The instruction is 3 bytes long (`49 89 d1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 77, line 74: `xor ecx, ecx`

*place 1: nothing special*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a1476 <Start_Thread.Start_Thread_Push_Registers+10>:    xor    ecx,ecx
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r8  0x7ff6ce1a1450     140697996498000      * rip    0x7ff6ce1a1478     <Start_Thread.Start…
  rbx 0xb0               176                    r9  0x1                1                    * eflags 0x246              [ PF ZF IF ]
* rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x1                1                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff6ce1a7048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x000000000000002d    0x00007ff6ce1a14e2
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ecx`. Before, it held `0xce1a1450` (with a sign that is -837151664).
- **Registers:**  `rcx` was `0x7ff6ce1a1450` and is now `0x0`. `rip` was `0x7ff6ce1a1476` and is now `0x7ff6ce1a1478`. The instruction is 2 bytes long (`31 c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 77, line 75: `xor edx, edx`

*place 2: normal size of the stack*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a1478 <Start_Thread.Start_Thread_Push_Registers+12>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r8  0x7ff6ce1a1450     140697996498000      * rip    0x7ff6ce1a147a     <Start_Thread.Start…
  rbx 0xb0               176                    r9  0x1                1                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff6ce1a7048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x000000000000002d    0x00007ff6ce1a14e2
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held `1`.
- **Registers:**  `rdx` was `0x1` and is now `0x0`. `rip` was `0x7ff6ce1a1478` and is now `0x7ff6ce1a147a`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 77, line 76: `mov qword [rsp+32], 0`

*place 5: start at once*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a147a <Start_Thread.Start_Thread_Push_Registers+14>:    mov    QWORD PTR [rsp+0x20],0x0
(gdb) x/8xb 0x5ffe30
0x5ffe30:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r8  0x7ff6ce1a1450     140697996498000      * rip    0x7ff6ce1a1483     <Start_Thread.Start…
  rbx 0xb0               176                    r9  0x1                1                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff6ce1a7048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x000000000000002d    0x00007ff6ce1a14e2
(gdb) x/8xb 0x5ffe30
0x5ffe30:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6290960 (in hex `0x5ffe10`). It calculates `rsp+0x20` and gets `0x5ffe30`. It puts the number `0` into the memory at `[rsp+32]`. That fills 8 bytes. The same number was already there, so nothing looks different, but the copy did happen.
- **Registers:**  `rip` was `0x7ff6ce1a147a` and is now `0x7ff6ce1a1483`. The instruction is 9 bytes long (`48 c7 44 24 20 00 00 00 00`), so the next one begins 9 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x5ffe30`: `00 00 00 00 00 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 27 of 77, line 77: `mov qword [rsp+40], 0`

*place 6: no second name*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a1483 <Start_Thread.Start_Thread_Push_Registers+23>:    mov    QWORD PTR [rsp+0x28],0x0
(gdb) x/8xb 0x5ffe38
0x5ffe38:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r8  0x7ff6ce1a1450     140697996498000      * rip    0x7ff6ce1a148c     <Start_Thread.Start…
  rbx 0xb0               176                    r9  0x1                1                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff6ce1a7048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x000000000000002d    0x00007ff6ce1a14e2
(gdb) x/8xb 0x5ffe38
0x5ffe38:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6290960 (in hex `0x5ffe10`). It calculates `rsp+0x28` and gets `0x5ffe38`. It puts the number `0` into the memory at `[rsp+40]`. That fills 8 bytes. The same number was already there, so nothing looks different, but the copy did happen.
- **Registers:**  `rip` was `0x7ff6ce1a1483` and is now `0x7ff6ce1a148c`. The instruction is 9 bytes long (`48 c7 44 24 28 00 00 00 00`), so the next one begins 9 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x5ffe38`: `00 00 00 00 00 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 28 of 77, line 78: `call CreateThread`

*ask Windows*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a148c <Start_Thread.Start_Thread_Push_Registers+32>:    call   0x7ff6ce1a2918 <CreateThread>
(gdb) nexti
(gdb) info registers
* rax 0xb8               184                  * r8  0x5ff6a8           6289064              * rip    0x7ff6ce1a1491     <Start_Thread.Start…
  rbx 0xb0               176                  * r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0xb7569bda4f800000 -5235826154832658432   r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff6ce1a7048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x000000000000002d    0x00007ff6ce1a14e2
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `CreateThread`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 184 (in hex `0xb8`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xb0` and is now `0xb8`. `rcx` was `0x0` and is now `0xb7569bda4f800000`. `r8` was `0x7ff6ce1a1450` and is now `0x5ff6a8`. `r9` was `0x1` and is now `0x0`. `rip` was `0x7ff6ce1a148c` and is now `0x7ff6ce1a1491`. The instruction is 5 bytes long (`e8 87 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 77, line 80: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a1491 <Start_Thread.Start_Thread_Pop_Registers>:    add    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0xb8               184                    r8  0x5ff6a8           6289064              * rip    0x7ff6ce1a1495     <Start_Thread.Start…
  rbx 0xb0               176                    r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0xb7569bda4f800000 -5235826154832658432   r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff6ce1a14e2    0x00007ff6ce1a7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff6ce1a7040
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0xb7    0x06    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6290960 (in hex `0x5ffe10`). The processor calculates 6290960 + 56 = 6291016 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe10` and is now `0x5ffe48`. `rip` was `0x7ff6ce1a1491` and is now `0x7ff6ce1a1495`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 30 of 77, line 81: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a1495 <Start_Thread.Start_Thread_Pop_Registers+4>:    ret
(gdb) stepi
[New Thread 1916.0x50ac]
(gdb) info registers
  rax 0xb8               184                    r8  0x5ff6a8           6289064              * rip    0x7ff6ce1a14e2     <main+44>
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0xb7569bda4f800000 -5235826154832658432   r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6ce1a7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6ce1a7040    0x00007ff6ce1a10c9
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x2b    0x0a    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6ce1a14e2`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff6ce1a1495` and is now `0x7ff6ce1a14e2`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `e2 14 1a ce f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 31 of 77, line 125: `mov r12, rax`

*keep its name*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a14e2 <main+44>:    mov    r12,rax
(gdb) stepi
(gdb) info registers
  rax 0xb8               184                    r8  0x5ff6a8           6289064              * rip    0x7ff6ce1a14e5     <main+47>
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0xb7569bda4f800000 -5235826154832658432   r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0xb8               184                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6ce1a7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6ce1a7040    0x00007ff6ce1a10c9
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0xf4    0x16    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rax` into `r12`. The number is 184 (in hex `0xb8`). Before, `r12` held `1`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x1` and is now `0xb8`. `rip` was `0x7ff6ce1a14e2` and is now `0x7ff6ce1a14e5`. The instruction is 3 bytes long (`49 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 77, line 126: `mov rcx, rbx`

*load the first name*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a14e5 <main+47>:    mov    rcx,rbx
(gdb) stepi
(gdb) info registers
  rax 0xb8               184                    r8  0x5ff6a8           6289064              * rip    0x7ff6ce1a14e8     <main+50>
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0xb0               176                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb8               184                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6ce1a7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6ce1a7040    0x00007ff6ce1a10c9
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0xf4    0x16    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rcx`. The number is 176 (in hex `0xb0`). Before, `rcx` held `0xb7569bda4f800000`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0xb7569bda4f800000` and is now `0xb0`. `rip` was `0x7ff6ce1a14e5` and is now `0x7ff6ce1a14e8`. The instruction is 3 bytes long (`48 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 77, line 127: `call Wait_For`

*wait for its end*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a14e8 <main+50>:    call   0x7ff6ce1a1496 <Wait_For.Wait_For_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xb8               184                    r8  0x5ff6a8           6289064              * rip    0x7ff6ce1a1496     <Wait_For.Wait_For_…
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0xb0               176                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb8               184                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff6ce1a14ed    0x00007ff6ce1a7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff6ce1a7040
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x93    0x19    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6ce1a14ed`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Wait_For`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff6ce1a14e8` and is now `0x7ff6ce1a1496`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `ed 14 1a ce f6 7f 00 00`. As a number that is `0x7ff6ce1a14ed`.

#### Step 34 of 77, line 93: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a1496 <Wait_For.Wait_For_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0xb8               184                    r8  0x5ff6a8           6289064              * rip    0x7ff6ce1a1497     <Wait_For.Wait_For_…
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0xb0               176                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb8               184                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00000000000000b0    0x00007ff6ce1a14ed
0x5ffe50:    0x00007ff6ce1a7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x93    0x19    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe48` becomes `0x5ffe40`. Then the number 176 (in hex `0xb0`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe40`. `rip` was `0x7ff6ce1a1496` and is now `0x7ff6ce1a1497`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe40`, holds `b0 00 00 00 00 00 00 00`. As a number that is 176 (in hex `0xb0`).

#### Step 35 of 77, line 94: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a1497 <Wait_For.Wait_For_Push_Registers+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0xb8               184                    r8  0x5ff6a8           6289064              * rip    0x7ff6ce1a149b     <Wait_For.Wait_For_…
  rbx 0xb0               176                    r9  0x0                0                    * eflags 0x202              [ IF ]
  rcx 0xb0               176                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb8               184                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x00000000000000b0    0x00007ff6ce1a14ed
0x5ffe50:    0x00007ff6ce1a7040    0x0000000000000001
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0xcc    0x20    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291008 (in hex `0x5ffe40`). The processor calculates 6291008 − 32 = 6290976 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe20`. `rip` was `0x7ff6ce1a1497` and is now `0x7ff6ce1a149b`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 36 of 77, line 95: `mov rbx, rcx`

*keep the name*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a149b <Wait_For.Wait_For_Push_Registers+5>:    mov    rbx,rcx
(gdb) stepi
(gdb) info registers
  rax 0xb8               184                    r8  0x5ff6a8           6289064              * rip    0x7ff6ce1a149e     <Wait_For.Wait_For_…
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0xb0               176                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb8               184                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x00000000000000b0    0x00007ff6ce1a14ed
0x5ffe50:    0x00007ff6ce1a7040    0x0000000000000001
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0xa2    0x25    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rcx` into `rbx`. The number is 176 (in hex `0xb0`). The same number was already there, so nothing looks different, but the copy did happen. `rcx` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6ce1a149b` and is now `0x7ff6ce1a149e`. The instruction is 3 bytes long (`48 89 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 77, line 96: `mov edx, FOREVER`

*wait as long as necessary*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a149e <Wait_For.Wait_For_Push_Registers+8>:    mov    edx,0xffffffff
(gdb) stepi
(gdb) info registers
  rax 0xb8               184                    r8  0x5ff6a8           6289064              * rip    0x7ff6ce1a14a3     <Wait_For.Wait_For_…
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0xb0               176                    r10 0x0                0                      cs     0x33               51
* rdx 0xffffffff         4294967295             r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb8               184                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x00000000000000b0    0x00007ff6ce1a14ed
0x5ffe50:    0x00007ff6ce1a7040    0x0000000000000001
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x35    0x2b    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `0xffffffff` into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0xffffffff`. `rip` was `0x7ff6ce1a149e` and is now `0x7ff6ce1a14a3`. The instruction is 5 bytes long (`ba ff ff ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 77, line 97: `call WaitForSingleObject`

*wait*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a14a3 <Wait_For.Wait_For_Push_Registers+13>:    call   0x7ff6ce1a28c0 <WaitForSingleObject>
(gdb) nexti
[Thread 1916.0x3678 exited with code 0]
(gdb) info registers
* rax 0x0                0                    * r8  0x5ffd78           6290808              * rip    0x7ff6ce1a14a8     <Wait_For.Wait_For_…
  rbx 0xb0               176                    r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x7ffd18976474     140725016028276        r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb8               184                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000000000b0    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x00000000000000b0
0x5ffe40:    0x00000000000000b0    0x00007ff6ce1a14ed
0x5ffe50:    0x00007ff6ce1a7040    0x0000000000000001
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x03    0x41    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `WaitForSingleObject`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xb8` and is now `0x0`. `rcx` was `0xb0` and is now `0x7ffd18976474`. `rdx` was `0xffffffff` and is now `0x0`. `r8` was `0x5ff6a8` and is now `0x5ffd78`. `rip` was `0x7ff6ce1a14a3` and is now `0x7ff6ce1a14a8`. The instruction is 5 bytes long (`e8 18 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 39 of 77, line 98: `mov rcx, rbx`

*load the name*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a14a8 <Wait_For.Wait_For_Push_Registers+18>:    mov    rcx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x5ffd78           6290808              * rip    0x7ff6ce1a14ab     <Wait_For.Wait_For_…
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0xb0               176                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb8               184                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000000000b0    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x00000000000000b0
0x5ffe40:    0x00000000000000b0    0x00007ff6ce1a14ed
0x5ffe50:    0x00007ff6ce1a7040    0x0000000000000001
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x0d    0x48    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rcx`. The number is 176 (in hex `0xb0`). Before, `rcx` held `0x7ffd18976474`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x7ffd18976474` and is now `0xb0`. `rip` was `0x7ff6ce1a14a8` and is now `0x7ff6ce1a14ab`. The instruction is 3 bytes long (`48 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 77, line 99: `call CloseHandle`

*nobody needs it any more*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a14ab <Wait_For.Wait_For_Push_Registers+21>:    call   0x7ff6ce1a2920 <CloseHandle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x5ffde8           6290920              * rip    0x7ff6ce1a14b0     <Wait_For.Wait_For_…
  rbx 0xb0               176                    r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0x7ffd189765d4     140725016028628        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb8               184                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000000000b0    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x00000000000000b0
0x5ffe40:    0x00000000000000b0    0x00007ff6ce1a14ed
0x5ffe50:    0x00007ff6ce1a7040    0x0000000000000001
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0xcf    0x5d    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `CloseHandle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0xb0` and is now `0x7ffd189765d4`. `r8` was `0x5ffd78` and is now `0x5ffde8`. `rip` was `0x7ff6ce1a14ab` and is now `0x7ff6ce1a14b0`. The instruction is 5 bytes long (`e8 70 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 41 of 77, line 101: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a14b0 <Wait_For.Wait_For_Pop_Registers>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff6ce1a14b4     <Wait_For.Wait_For_…
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189765d4     140725016028628        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb8               184                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00000000000000b0    0x00007ff6ce1a14ed
0x5ffe50:    0x00007ff6ce1a7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0xcf    0x5d    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 + 32 = 6291008 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe40`. `rip` was `0x7ff6ce1a14b0` and is now `0x7ff6ce1a14b4`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 42 of 77, line 102: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a14b4 <Wait_For.Wait_For_Pop_Registers+4>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff6ce1a14b5     <Wait_For.Wait_For_…
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189765d4     140725016028628        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb8               184                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff6ce1a14ed    0x00007ff6ce1a7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff6ce1a7040
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x59    0x61    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: 176 (in hex `0xb0`). Then `rsp` becomes 8 larger: `0x5ffe40` becomes `0x5ffe48`.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe48`. `rip` was `0x7ff6ce1a14b4` and is now `0x7ff6ce1a14b5`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe40`. There stood `b0 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 43 of 77, line 103: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a14b5 <Wait_For.Wait_For_Pop_Registers+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff6ce1a14ed     <main+55>
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189765d4     140725016028628        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb8               184                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6ce1a7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6ce1a7040    0x00007ff6ce1a10c9
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0xd2    0x64    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6ce1a14ed`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff6ce1a14b5` and is now `0x7ff6ce1a14ed`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `ed 14 1a ce f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 44 of 77, line 128: `mov rcx, r12`

*load the second name*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a14ed <main+55>:    mov    rcx,r12
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff6ce1a14f0     <main+58>
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x202              [ IF ]
* rcx 0xb8               184                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb8               184                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6ce1a7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6ce1a7040    0x00007ff6ce1a10c9
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0xe5    0x67    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `r12` into `rcx`. The number is 184 (in hex `0xb8`). Before, `rcx` held `0x7ffd189765d4`. That old number is gone now. `r12` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x7ffd189765d4` and is now `0xb8`. `rip` was `0x7ff6ce1a14ed` and is now `0x7ff6ce1a14f0`. The instruction is 3 bytes long (`4c 89 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 77, line 129: `call Wait_For`

*wait for its end*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a14f0 <main+58>:    call   0x7ff6ce1a1496 <Wait_For.Wait_For_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff6ce1a1496     <Wait_For.Wait_For_…
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0xb8               184                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb8               184                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff6ce1a14f5    0x00007ff6ce1a7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff6ce1a7040
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0xec    0x6e    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6ce1a14f5`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Wait_For`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff6ce1a14f0` and is now `0x7ff6ce1a1496`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `f5 14 1a ce f6 7f 00 00`. As a number that is `0x7ff6ce1a14f5`.

#### Step 46 of 77, line 93: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a1496 <Wait_For.Wait_For_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff6ce1a1497     <Wait_For.Wait_For_…
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0xb8               184                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb8               184                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00000000000000b0    0x00007ff6ce1a14f5
0x5ffe50:    0x00007ff6ce1a7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0xec    0x6e    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe48` becomes `0x5ffe40`. Then the number 176 (in hex `0xb0`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe40`. `rip` was `0x7ff6ce1a1496` and is now `0x7ff6ce1a1497`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe40`, holds `b0 00 00 00 00 00 00 00`. As a number that is 176 (in hex `0xb0`).

#### Step 47 of 77, line 94: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a1497 <Wait_For.Wait_For_Push_Registers+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff6ce1a149b     <Wait_For.Wait_For_…
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0xb8               184                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb8               184                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000000000b0    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x00000000000000b0
0x5ffe40:    0x00000000000000b0    0x00007ff6ce1a14f5
0x5ffe50:    0x00007ff6ce1a7040    0x0000000000000001
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0xb0    0x72    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291008 (in hex `0x5ffe40`). The processor calculates 6291008 − 32 = 6290976 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe20`. `rip` was `0x7ff6ce1a1497` and is now `0x7ff6ce1a149b`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 48 of 77, line 95: `mov rbx, rcx`

*keep the name*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a149b <Wait_For.Wait_For_Push_Registers+5>:    mov    rbx,rcx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff6ce1a149e     <Wait_For.Wait_For_…
* rbx 0xb8               184                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0xb8               184                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb8               184                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000000000b0    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x00000000000000b0
0x5ffe40:    0x00000000000000b0    0x00007ff6ce1a14f5
0x5ffe50:    0x00007ff6ce1a7040    0x0000000000000001
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x0f    0x7b    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rcx` into `rbx`. The number is 184 (in hex `0xb8`). Before, `rbx` held 176 (in hex `0xb0`). That old number is gone now. `rcx` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0xb0` and is now `0xb8`. `rip` was `0x7ff6ce1a149b` and is now `0x7ff6ce1a149e`. The instruction is 3 bytes long (`48 89 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 77, line 96: `mov edx, FOREVER`

*wait as long as necessary*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a149e <Wait_For.Wait_For_Push_Registers+8>:    mov    edx,0xffffffff
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff6ce1a14a3     <Wait_For.Wait_For_…
  rbx 0xb8               184                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0xb8               184                    r10 0x0                0                      cs     0x33               51
* rdx 0xffffffff         4294967295             r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb8               184                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000000000b0    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x00000000000000b0
0x5ffe40:    0x00000000000000b0    0x00007ff6ce1a14f5
0x5ffe50:    0x00007ff6ce1a7040    0x0000000000000001
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0xfa    0x7d    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `0xffffffff` into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0xffffffff`. `rip` was `0x7ff6ce1a149e` and is now `0x7ff6ce1a14a3`. The instruction is 5 bytes long (`ba ff ff ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 77, line 97: `call WaitForSingleObject`

*wait*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a14a3 <Wait_For.Wait_For_Push_Registers+13>:    call   0x7ff6ce1a28c0 <WaitForSingleObject>
(gdb) nexti
[Thread 1916.0x50ac exited with code 0]
(gdb) info registers
* rax 0x0                0                    * r8  0x5ffd78           6290808              * rip    0x7ff6ce1a14a8     <Wait_For.Wait_For_…
  rbx 0xb8               184                    r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x7ffd18976474     140725016028276        r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb8               184                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000000000b8    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x00000000000000b8
0x5ffe40:    0x00000000000000b0    0x00007ff6ce1a14f5
0x5ffe50:    0x00007ff6ce1a7040    0x0000000000000001
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0xa3    0x74    0x12    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `WaitForSingleObject`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0xb8` and is now `0x7ffd18976474`. `rdx` was `0xffffffff` and is now `0x0`. `r8` was `0x5ffde8` and is now `0x5ffd78`. `rip` was `0x7ff6ce1a14a3` and is now `0x7ff6ce1a14a8`. The instruction is 5 bytes long (`e8 18 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 51 of 77, line 98: `mov rcx, rbx`

*load the name*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a14a8 <Wait_For.Wait_For_Push_Registers+18>:    mov    rcx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x5ffd78           6290808              * rip    0x7ff6ce1a14ab     <Wait_For.Wait_For_…
  rbx 0xb8               184                    r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0xb8               184                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb8               184                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000000000b8    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x00000000000000b8
0x5ffe40:    0x00000000000000b0    0x00007ff6ce1a14f5
0x5ffe50:    0x00007ff6ce1a7040    0x0000000000000001
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0xa3    0x74    0x12    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rcx`. The number is 184 (in hex `0xb8`). Before, `rcx` held `0x7ffd18976474`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x7ffd18976474` and is now `0xb8`. `rip` was `0x7ff6ce1a14a8` and is now `0x7ff6ce1a14ab`. The instruction is 3 bytes long (`48 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 77, line 99: `call CloseHandle`

*nobody needs it any more*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a14ab <Wait_For.Wait_For_Push_Registers+21>:    call   0x7ff6ce1a2920 <CloseHandle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x5ffde8           6290920              * rip    0x7ff6ce1a14b0     <Wait_For.Wait_For_…
  rbx 0xb8               184                    r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0x7ffd189765d4     140725016028628        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb8               184                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000000000b8    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x00000000000000b8
0x5ffe40:    0x00000000000000b0    0x00007ff6ce1a14f5
0x5ffe50:    0x00007ff6ce1a7040    0x0000000000000001
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0xa3    0x74    0x12    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `CloseHandle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0xb8` and is now `0x7ffd189765d4`. `r8` was `0x5ffd78` and is now `0x5ffde8`. `rip` was `0x7ff6ce1a14ab` and is now `0x7ff6ce1a14b0`. The instruction is 5 bytes long (`e8 70 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 53 of 77, line 101: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a14b0 <Wait_For.Wait_For_Pop_Registers>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff6ce1a14b4     <Wait_For.Wait_For_…
  rbx 0xb8               184                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189765d4     140725016028628        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb8               184                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00000000000000b0    0x00007ff6ce1a14f5
0x5ffe50:    0x00007ff6ce1a7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0xa3    0x74    0x12    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 + 32 = 6291008 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe40`. `rip` was `0x7ff6ce1a14b0` and is now `0x7ff6ce1a14b4`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 54 of 77, line 102: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a14b4 <Wait_For.Wait_For_Pop_Registers+4>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff6ce1a14b5     <Wait_For.Wait_For_…
* rbx 0xb0               176                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189765d4     140725016028628        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb8               184                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff6ce1a14f5    0x00007ff6ce1a7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff6ce1a7040
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0xa3    0x74    0x12    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: 176 (in hex `0xb0`). Then `rsp` becomes 8 larger: `0x5ffe40` becomes `0x5ffe48`.
- **Registers:**  `rbx` was `0xb8` and is now `0xb0`. `rsp` was `0x5ffe40` and is now `0x5ffe48`. `rip` was `0x7ff6ce1a14b4` and is now `0x7ff6ce1a14b5`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe40`. There stood `b0 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 55 of 77, line 103: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a14b5 <Wait_For.Wait_For_Pop_Registers+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff6ce1a14f5     <main+63>
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189765d4     140725016028628        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb8               184                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6ce1a7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6ce1a7040    0x00007ff6ce1a10c9
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0xa3    0x74    0x12    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6ce1a14f5`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff6ce1a14b5` and is now `0x7ff6ce1a14f5`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `f5 14 1a ce f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 56 of 77, line 130: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a14f5 <main+63>:    lea    rcx,[rip+0x1b08]        # 0x7ff6ce1a3004 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff6ce1a14fc     <main+70>
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x202              [ IF ]
* rcx 0x7ff6ce1a3004     140697996505092        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb8               184                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6ce1a7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6ce1a7040    0x00007ff6ce1a10c9
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0xa3    0x74    0x12    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6ce1a3004` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x7ffd189765d4` and is now `0x7ff6ce1a3004`. `rip` was `0x7ff6ce1a14f5` and is now `0x7ff6ce1a14fc`. The instruction is 7 bytes long (`48 8d 0d 08 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 77, line 131: `mov edx, [Counter]`

*load the counter*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a14fc <main+70>:    mov    edx,DWORD PTR [rip+0x1afe]        # 0x7ff6ce1a3000 <__data_start__>
(gdb) x/4xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0xa3    0x74    0x12    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff6ce1a1502     <main+76>
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ff6ce1a3004     140697996505092        r10 0x0                0                      cs     0x33               51
* rdx 0x1274a3           1209507                r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb8               184                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6ce1a7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6ce1a7040    0x00007ff6ce1a10c9
(gdb) x/4xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0xa3    0x74    0x12    0x00
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0xa3    0x74    0x12    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6ce1a3000`. That is the place that we call `Counter`. It copies 4 bytes from the memory at `[Counter]` into `edx`. The number is 1209507 (in hex `0x1274a3`). Before, `edx` held `0`. That old number is gone now. The memory at `[Counter]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x1274a3`. `rip` was `0x7ff6ce1a14fc` and is now `0x7ff6ce1a1502`. The instruction is 6 bytes long (`8b 15 fe 1a 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6ce1a3000` (`Counter`): `a3 74 12 00`. The lowest byte stands first. Reading does not change them. As a number that is 1209507 (in hex `0x1274a3`).

#### Step 58 of 77, line 132: `mov r8d, 2*ROUNDS`

*load the right number*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a1502 <main+76>:    mov    r8d,0x1e8480
(gdb) stepi
(gdb) info registers
  rax 0x1                1                    * r8  0x1e8480           2000000              * rip    0x7ff6ce1a1508     <main+82>
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ff6ce1a3004     140697996505092        r10 0x0                0                      cs     0x33               51
  rdx 0x1274a3           1209507                r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb8               184                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6ce1a7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6ce1a7040    0x00007ff6ce1a10c9
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0xa3    0x74    0x12    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 2000000 (in hex `0x1e8480`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0x5ffde8`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x5ffde8` and is now `0x1e8480`. `rip` was `0x7ff6ce1a1502` and is now `0x7ff6ce1a1508`. The instruction is 6 bytes long (`41 b8 80 84 1e 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 77, line 133: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a1508 <main+82>:    call   0x7ff6ce1a2660 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x1b               27                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ce1a150d     <main.main_Pop_Regi…
  rbx 0xb0               176                  * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa69           6290025                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xb8               184                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6ce1a7040    0x00000000001274a3
0x5ffe60:    0x00000000001e8480    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6ce1a7040    0x00007ff6ce1a10c9
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0xa3    0x74    0x12    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 27 (in hex `0x1b`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x1b`. `rcx` was `0x7ff6ce1a3004` and is now `0x5ffda0`. `rdx` was `0x1274a3` and is now `0x10000`. `r8` was `0x1e8480` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x2042`. `r10` was `0x0` and is now `0x5ffa69`. `r11` was `0x246` and is now `0x5ffca0`. `rip` was `0x7ff6ce1a1508` and is now `0x7ff6ce1a150d`. The instruction is 5 bytes long (`e8 53 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 60 of 77, line 135: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a150d <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ce1a150f     <main.main_Pop_Regi…
  rbx 0xb0               176                    r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa69           6290025                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xb8               184                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6ce1a7040    0x00000000001274a3
0x5ffe60:    0x00000000001e8480    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6ce1a7040    0x00007ff6ce1a10c9
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0xa3    0x74    0x12    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 27 (in hex `0x1b`).
- **Registers:**  `rax` was `0x1b` and is now `0x0`. `rip` was `0x7ff6ce1a150d` and is now `0x7ff6ce1a150f`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 77, line 136: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a150f <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ce1a1513     <main.main_Pop_Regi…
  rbx 0xb0               176                    r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa69           6290025                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xb8               184                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff6ce1a7040
0x5ffe88:    0x00007ff6ce1a10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6ce1a1520    0x00000000005ffedc
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0xa3    0x74    0x12    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 40 = 6291064 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe78`. `rip` was `0x7ff6ce1a150f` and is now `0x7ff6ce1a1513`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 62 of 77, line 137: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a1513 <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ce1a1515     <main.main_Pop_Regi…
  rbx 0xb0               176                    r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa69           6290025                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff6ce1a7040    0x00007ff6ce1a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6ce1a1520
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0xa3    0x74    0x12    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe78` becomes `0x5ffe80`.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe80`. `r12` was `0xb8` and is now `0x1`. `rip` was `0x7ff6ce1a1513` and is now `0x7ff6ce1a1515`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe78`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 63 of 77, line 138: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a1515 <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ce1a1516     <main.main_Pop_Regi…
* rbx 0x7ff6ce1a7040     140697996521536        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa69           6290025                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6ce1a10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6ce1a1520    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0xa3    0x74    0x12    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff6ce1a7040`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0xb0` and is now `0x7ff6ce1a7040`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff6ce1a1515` and is now `0x7ff6ce1a1516`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `40 70 1a ce f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 64 of 77, line 139: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a1516 <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6ce1a10c9     <__tmainCRTStartup+…
  rbx 0x7ff6ce1a7040     140697996521536        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa69           6290025                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6487f0           6588400                es     0x2b               43
  rbp 0x7ff6ce1a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x64bdc0           6602176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6ce1a1520
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0xa3    0x74    0x12    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6ce1a10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff6ce1a1516` and is now `0x7ff6ce1a10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 1a ce f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**Once more from the start.** Some lines run only when somebody else calls them, for example the system. Start the program again, and answer `y` if `gdb` asks. It stops at `main`. Then let it run to such a line:

```powershell
(gdb) run
(gdb) tbreak *main-102
(gdb) continue
```

#### Step 65 of 77, line 50: `mov r10d, ROUNDS`

*load the rounds*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a1450 <Work.Work_Start>:    mov    r10d,0xf4240
(gdb) stepi
(gdb) info registers
  rax 0x7ff6ce1a1450     140697996498000        r8  0x0                0                    * rip    0x7ff6ce1a1456     <Work.Work_Next>
  rbx 0x0                0                      r9  0x7ff6ce1a1450     140697996498000        eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                    * r10 0xf4240            1000000                cs     0x33               51
  rdx 0x7ff6ce1a1450     140697996498000        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xc7ff58           0xc7ff58               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc7ff58:    0x00007ffd17d5dda7    0x0000000000000000
0xc7ff68:    0x0000000000000000    0x0000000000000000
0xc7ff78:    0x0000000000000000    0x0000000000000000
0xc7ff88:    0x00007ffd188d9c6c    0x0000000000000000
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 1000000 (in hex `0xf4240`) into `r10d`. That fills 4 bytes. Before, `r10d` held `0`. That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x0` and is now `0xf4240`. `rip` was `0x7ff6ce1a1450` and is now `0x7ff6ce1a1456`. The instruction is 6 bytes long (`41 ba 40 42 0f 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 77, line 52: `mov eax, [Counter]`

*load the counter*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a1456 <Work.Work_Next>:    mov    eax,DWORD PTR [rip+0x1ba4]        # 0x7ff6ce1a3000 <__data_start__>
(gdb) x/4xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x0                0                    * rip    0x7ff6ce1a145c     <Work.Work_Next+6>
  rbx 0x0                0                      r9  0x7ff6ce1a1450     140697996498000        eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0xf4240            1000000                cs     0x33               51
  rdx 0x7ff6ce1a1450     140697996498000        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xc7ff58           0xc7ff58               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc7ff58:    0x00007ffd17d5dda7    0x0000000000000000
0xc7ff68:    0x0000000000000000    0x0000000000000000
0xc7ff78:    0x0000000000000000    0x0000000000000000
0xc7ff88:    0x00007ffd188d9c6c    0x0000000000000000
(gdb) x/4xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x00    0x00    0x00    0x00
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6ce1a3000`. That is the place that we call `Counter`. It copies 4 bytes from the memory at `[Counter]` into `eax`. The number is `0`. Before, `eax` held `0xce1a1450`. That old number is gone now. The memory at `[Counter]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff6ce1a1450` and is now `0x0`. `rip` was `0x7ff6ce1a1456` and is now `0x7ff6ce1a145c`. The instruction is 6 bytes long (`8b 05 a4 1b 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6ce1a3000` (`Counter`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 67 of 77, line 53: `inc eax`

*add 1*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a145c <Work.Work_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x0                0                    * rip    0x7ff6ce1a145e     <Work.Work_Next+8>
  rbx 0x0                0                      r9  0x7ff6ce1a1450     140697996498000      * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0xf4240            1000000                cs     0x33               51
  rdx 0x7ff6ce1a1450     140697996498000        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xc7ff58           0xc7ff58               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc7ff58:    0x00007ffd17d5dda7    0x0000000000000000
0xc7ff68:    0x0000000000000000    0x0000000000000000
0xc7ff78:    0x0000000000000000    0x0000000000000000
0xc7ff88:    0x00007ffd188d9c6c    0x0000000000000000
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x00    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `eax` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x7ff6ce1a145c` and is now `0x7ff6ce1a145e`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 77, line 54: `mov [Counter], eax`

*store the counter*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a145e <Work.Work_Next+8>:    mov    DWORD PTR [rip+0x1b9c],eax        # 0x7ff6ce1a3000 <__data_start__>
(gdb) x/4xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff6ce1a1464     <Work.Work_Next+14>
  rbx 0x0                0                      r9  0x7ff6ce1a1450     140697996498000        eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0xf4240            1000000                cs     0x33               51
  rdx 0x7ff6ce1a1450     140697996498000        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xc7ff58           0xc7ff58               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc7ff58:    0x00007ffd17d5dda7    0x0000000000000000
0xc7ff68:    0x0000000000000000    0x0000000000000000
0xc7ff78:    0x0000000000000000    0x0000000000000000
0xc7ff88:    0x00007ffd188d9c6c    0x0000000000000000
(gdb) x/4xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x01    0x00    0x00    0x00
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x01    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6ce1a3000`. That is the place that we call `Counter`. It copies 4 bytes from `eax` into the memory at `[Counter]`. The number is `1`. Before, the memory at `[Counter]` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6ce1a145e` and is now `0x7ff6ce1a1464`. The instruction is 6 bytes long (`89 05 9c 1b 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6ce1a3000` (`Counter`) were `00 00 00 00` and are now `01 00 00 00`. The lowest byte stands first. As a number that is `1`.

#### Step 69 of 77, line 55: `dec r10d`

*one round less*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a1464 <Work.Work_Next+14>:    dec    r10d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff6ce1a1467     <Work.Work_Next+17>
  rbx 0x0                0                      r9  0x7ff6ce1a1450     140697996498000      * eflags 0x216              [ PF AF IF ]
  rcx 0x0                0                    * r10 0xf423f            999999                 cs     0x33               51
  rdx 0x7ff6ce1a1450     140697996498000        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xc7ff58           0xc7ff58               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc7ff58:    0x00007ffd17d5dda7    0x0000000000000000
0xc7ff68:    0x0000000000000000    0x0000000000000000
0xc7ff78:    0x0000000000000000    0x0000000000000000
0xc7ff88:    0x00007ffd188d9c6c    0x0000000000000000
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x01    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `r10d` held 1000000 (in hex `0xf4240`). `dec` subtracts 1, and now it holds 999999 (in hex `0xf423f`).
- **Registers:**  `r10` was `0xf4240` and is now `0xf423f`. `rip` was `0x7ff6ce1a1464` and is now `0x7ff6ce1a1467`. The instruction is 3 bytes long (`41 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 77, line 56: `jnz .Work_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a1467 <Work.Work_Next+17>:    jne    0x7ff6ce1a1456 <Work.Work_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff6ce1a1456     <Work.Work_Next>
  rbx 0x0                0                      r9  0x7ff6ce1a1450     140697996498000        eflags 0x216              [ PF AF IF ]
  rcx 0x0                0                      r10 0xf423f            999999                 cs     0x33               51
  rdx 0x7ff6ce1a1450     140697996498000        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xc7ff58           0xc7ff58               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc7ff58:    0x00007ffd17d5dda7    0x0000000000000000
0xc7ff68:    0x0000000000000000    0x0000000000000000
0xc7ff78:    0x0000000000000000    0x0000000000000000
0xc7ff88:    0x00007ffd188d9c6c    0x0000000000000000
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x01    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Work_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6ce1a1467` and is now `0x7ff6ce1a1456`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 77, line 52: `mov eax, [Counter]`

*load the counter*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a1456 <Work.Work_Next>:    mov    eax,DWORD PTR [rip+0x1ba4]        # 0x7ff6ce1a3000 <__data_start__>
(gdb) x/4xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff6ce1a145c     <Work.Work_Next+6>
  rbx 0x0                0                      r9  0x7ff6ce1a1450     140697996498000        eflags 0x216              [ PF AF IF ]
  rcx 0x0                0                      r10 0xf423f            999999                 cs     0x33               51
  rdx 0x7ff6ce1a1450     140697996498000        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xc7ff58           0xc7ff58               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc7ff58:    0x00007ffd17d5dda7    0x0000000000000000
0xc7ff68:    0x0000000000000000    0x0000000000000000
0xc7ff78:    0x0000000000000000    0x0000000000000000
0xc7ff88:    0x00007ffd188d9c6c    0x0000000000000000
(gdb) x/4xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x01    0x00    0x00    0x00
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x01    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6ce1a3000`. That is the place that we call `Counter`. It copies 4 bytes from the memory at `[Counter]` into `eax`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. The memory at `[Counter]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff6ce1a1456` and is now `0x7ff6ce1a145c`. The instruction is 6 bytes long (`8b 05 a4 1b 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6ce1a3000` (`Counter`): `01 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 72 of 77, line 53: `inc eax`

*add 1*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a145c <Work.Work_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0x2                2                      r8  0x0                0                    * rip    0x7ff6ce1a145e     <Work.Work_Next+8>
  rbx 0x0                0                      r9  0x7ff6ce1a1450     140697996498000      * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0xf423f            999999                 cs     0x33               51
  rdx 0x7ff6ce1a1450     140697996498000        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xc7ff58           0xc7ff58               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc7ff58:    0x00007ffd17d5dda7    0x0000000000000000
0xc7ff68:    0x0000000000000000    0x0000000000000000
0xc7ff78:    0x0000000000000000    0x0000000000000000
0xc7ff88:    0x00007ffd188d9c6c    0x0000000000000000
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x01    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `eax` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rax` was `0x1` and is now `0x2`. `rip` was `0x7ff6ce1a145c` and is now `0x7ff6ce1a145e`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 77, line 54: `mov [Counter], eax`

*store the counter*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a145e <Work.Work_Next+8>:    mov    DWORD PTR [rip+0x1b9c],eax        # 0x7ff6ce1a3000 <__data_start__>
(gdb) x/4xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x0                0                    * rip    0x7ff6ce1a1464     <Work.Work_Next+14>
  rbx 0x0                0                      r9  0x7ff6ce1a1450     140697996498000        eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0xf423f            999999                 cs     0x33               51
  rdx 0x7ff6ce1a1450     140697996498000        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xc7ff58           0xc7ff58               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc7ff58:    0x00007ffd17d5dda7    0x0000000000000000
0xc7ff68:    0x0000000000000000    0x0000000000000000
0xc7ff78:    0x0000000000000000    0x0000000000000000
0xc7ff88:    0x00007ffd188d9c6c    0x0000000000000000
(gdb) x/4xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x02    0x00    0x00    0x00
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x02    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6ce1a3000`. That is the place that we call `Counter`. It copies 4 bytes from `eax` into the memory at `[Counter]`. The number is `2`. Before, the memory at `[Counter]` held `1`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6ce1a145e` and is now `0x7ff6ce1a1464`. The instruction is 6 bytes long (`89 05 9c 1b 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6ce1a3000` (`Counter`) were `01 00 00 00` and are now `02 00 00 00`. The lowest byte stands first. As a number that is `2`.

#### Step 74 of 77, line 55: `dec r10d`

*one round less*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a1464 <Work.Work_Next+14>:    dec    r10d
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x0                0                    * rip    0x7ff6ce1a1467     <Work.Work_Next+17>
  rbx 0x0                0                      r9  0x7ff6ce1a1450     140697996498000        eflags 0x202              [ IF ]
  rcx 0x0                0                    * r10 0xf423e            999998                 cs     0x33               51
  rdx 0x7ff6ce1a1450     140697996498000        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xc7ff58           0xc7ff58               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc7ff58:    0x00007ffd17d5dda7    0x0000000000000000
0xc7ff68:    0x0000000000000000    0x0000000000000000
0xc7ff78:    0x0000000000000000    0x0000000000000000
0xc7ff88:    0x00007ffd188d9c6c    0x0000000000000000
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x02    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `r10d` held 999999 (in hex `0xf423f`). `dec` subtracts 1, and now it holds 999998 (in hex `0xf423e`).
- **Registers:**  `r10` was `0xf423f` and is now `0xf423e`. `rip` was `0x7ff6ce1a1464` and is now `0x7ff6ce1a1467`. The instruction is 3 bytes long (`41 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 77, line 56: `jnz .Work_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a1467 <Work.Work_Next+17>:    jne    0x7ff6ce1a1456 <Work.Work_Next>
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x0                0                    * rip    0x7ff6ce1a1456     <Work.Work_Next>
  rbx 0x0                0                      r9  0x7ff6ce1a1450     140697996498000        eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0xf423e            999998                 cs     0x33               51
  rdx 0x7ff6ce1a1450     140697996498000        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xc7ff58           0xc7ff58               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc7ff58:    0x00007ffd17d5dda7    0x0000000000000000
0xc7ff68:    0x0000000000000000    0x0000000000000000
0xc7ff78:    0x0000000000000000    0x0000000000000000
0xc7ff88:    0x00007ffd188d9c6c    0x0000000000000000
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0x02    0x00    0x00    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Work_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6ce1a1467` and is now `0x7ff6ce1a1456`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```powershell
(gdb) tbreak *main-77
(gdb) continue
```

#### Step 76 of 77, line 57: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a1469 <Work.Work_Next+19>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x0                0                    * rip    0x7ff6ce1a146b     <Work.Work_Next+21>
  rbx 0x0                0                      r9  0x7ff6ce1a1450     140697996498000        eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x7ff6ce1a1450     140697996498000        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xc7ff58           0xc7ff58               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc7ff58:    0x00007ffd17d5dda7    0x0000000000000000
0xc7ff68:    0x0000000000000000    0x0000000000000000
0xc7ff78:    0x0000000000000000    0x0000000000000000
0xc7ff88:    0x00007ffd188d9c6c    0x0000000000000000
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0xa0    0x8a    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 1016583 (in hex `0xf8307`).
- **Registers:**  `rax` was `0xf8307` and is now `0x0`. `rip` was `0x7ff6ce1a1469` and is now `0x7ff6ce1a146b`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 77, line 58: `ret`

*the thread ends here*

```text
(gdb) x/i $rip
=> 0x7ff6ce1a146b <Work.Work_Next+21>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ffd17d5dda7     <KERNEL32!BaseThrea…
  rbx 0x0                0                      r9  0x7ff6ce1a1450     140697996498000        eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x7ff6ce1a1450     140697996498000        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
* rsp 0xc7ff60           0xc7ff60               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc7ff60:    0x0000000000000000    0x0000000000000000
0xc7ff70:    0x0000000000000000    0x0000000000000000
0xc7ff80:    0x0000000000000000    0x00007ffd188d9c6c
0xc7ff90:    0x0000000000000000    0x0000000000000000
(gdb) x/22xb 0x7ff6ce1a3000
0x7ff6ce1a3000 <__data_start__>:    0xa0    0x8a    0x0f    0x00    0x63    0x6f    0x75    0x6e
0x7ff6ce1a3008 <Text+4>:    0x74    0x65    0x64    0x20    0x25    0x64    0x20    0x6f
0x7ff6ce1a3010 <Text+12>:    0x66    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffd17d5dda7`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0xc7ff58` and is now `0xc7ff60`. `rip` was `0x7ff6ce1a146b` and is now `0x7ffd17d5dda7`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0xc7ff58`. There stood `a7 dd d5 17 fd 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

---

## `door.asm`: the source code

```nasm
;
; FILE: door.asm
;
; DESCRIPTION:
; A lock made of one instruction.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern CloseHandle                                              ; closes a file
extern CreateThread                                             ; starts a thread
extern printf                                                   ; writes text on the screen
extern WaitForSingleObject                                      ; waits for a thread

global main                                                     ; let the linker see main

FOREVER                       equ -1                            ; wait without a limit

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Coins:
  dd        1000000                                             ; coins in the left bag
  dd        0                                                   ; coins in the right bag
Door:
  dd        0                                                   ; 1 while somebody is inside
Text:
  db        "left %d, right %d", 10, 0                          ; line for the result

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Waits until the door is open and closes it behind itself.
;
; @details xchg swaps in one single step, so only one thread can win.
;
; @param   None
; @retval  None
;
Enter_Door:
.Enter_Door_Try:
  mov       eax, 1                                              ; 1 means closed
  xchg      eax, [Door]                                         ; close it, and see how it was
  cmp       eax, 0                                              ; was it open?
  je        .Enter_Door_Done                                    ; yes, we are inside
  pause                                                         ; give the other one some time
  jmp       .Enter_Door_Try                                     ; try again
.Enter_Door_Done:
  ret                                                           ; return to caller

;
; @brief   Opens the door for the next one.
;
; @details Only the one who is inside may call it.
;
; @param   None
; @retval  None
;
Leave_Door:
.Leave_Door_Open:
  mov       dword [Door], 0                                     ; 0 means open
  ret                                                           ; return to caller

;
; @brief   Moves coins until the left bag is empty.
;
; @details Between the door and the end nobody else touches the bags.
;
; @param   rcx  a number that it does not need
; @retval  eax  0
;
Work:
.Work_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
.Work_Next:
  call      Enter_Door                                          ; wait until nobody is inside
  mov       r10d, [Coins]                                       ; load the left bag
  cmp       r10d, 0                                             ; is it empty?
  je        .Work_Empty                                         ; yes, stop
  dec       dword [Coins]                                       ; take one coin
  inc       dword [Coins+4]                                     ; put it into the right bag
  call      Leave_Door                                          ; let the others in
  jmp       .Work_Next                                          ; next coin
.Work_Empty:
  call      Leave_Door                                          ; let the others in
  xor       eax, eax                                            ; load 0, all is well
.Work_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Starts a function as a thread of its own.
;
; @details It returns at once. Both run at the same time now.
;
; @param   rcx  address of the function
; @param   rdx  a number for it
; @retval  rax  name of the thread
;
Start_Thread:
.Start_Thread_Push_Registers:
  sub       rsp, 56                                             ; 32 bytes, places 5 and 6, 8 more
  mov       r8, rcx                                             ; place 3: the function
  mov       r9, rdx                                             ; place 4: the number for it
  xor       ecx, ecx                                            ; place 1: nothing special
  xor       edx, edx                                            ; place 2: normal size of the stack
  mov       qword [rsp+32], 0                                   ; place 5: start at once
  mov       qword [rsp+40], 0                                   ; place 6: no second name
  call      CreateThread                                        ; ask Windows
.Start_Thread_Pop_Registers:
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Waits until a thread is at its end.
;
; @details While it waits, it needs no time of the processor.
;
; @param   rcx  name of the thread
; @retval  None
;
Wait_For:
.Wait_For_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the name
  mov       edx, FOREVER                                        ; wait as long as necessary
  call      WaitForSingleObject                                 ; wait
  mov       rcx, rbx                                            ; load the name
  call      CloseHandle                                         ; nobody needs it any more
.Wait_For_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Two threads move coins from the left bag to the right one.
;
; @details The sum must always be one million.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Work]                                         ; load address of the function
  mov       edx, 0                                              ; load the number for it
  call      Start_Thread                                        ; start the first one
  mov       rbx, rax                                            ; keep its name
  lea       rcx, [Work]                                         ; load address of the function
  mov       edx, 1                                              ; load the number for it
  call      Start_Thread                                        ; start the second one
  mov       r12, rax                                            ; keep its name
  mov       rcx, rbx                                            ; load the first name
  call      Wait_For                                            ; wait for its end
  mov       rcx, r12                                            ; load the second name
  call      Wait_For                                            ; wait for its end
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, [Coins]                                        ; load the left bag
  mov       r8d, [Coins+4]                                      ; load the right bag
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                        | **What it does**                                             |
| -------- | ------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                   | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern CloseHandle`            | `CloseHandle` is not in this file. The linker finds it in a library. |
| 15       | `extern CreateThread`           | `CreateThread` is not in this file. The linker finds it in a library. |
| 16       | `extern printf`                 | `printf` is not in this file. The linker finds it in a library. |
| 17       | `extern WaitForSingleObject`    | `WaitForSingleObject` is not in this file. The linker finds it in a library. |
| 19       | `global main`                   | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 21       | `FOREVER equ -1`                | It gives a number a name: `FOREVER` means `-1` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 27       | `section .data`                 | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 28       | `Coins:`                        | A name for the memory that follows. In the code, `Coins` is the address of its first byte, and `[Coins]` is what lies there. |
| 29       | `dd 1000000`                    | It writes a number into memory. `dd` means 4 bytes for each number. |
| 30       | `dd 0`                          | It writes a number into memory. `dd` means 4 bytes for each number. |
| 31       | `Door:`                         | A name for the memory that follows. In the code, `Door` is the address of its first byte, and `[Door]` is what lies there. |
| 32       | `dd 0`                          | It writes a number into memory. `dd` means 4 bytes for each number. |
| 33       | `Text:`                         | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 34       | `db "left %d, right %d", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 40       | `section .text`                 | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 50       | `Enter_Door:`                   | The function `Enter_Door` begins here. What it does: Waits until the door is open and closes it behind itself. |
| 51       | `.Enter_Door_Try:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Enter_Door_Try`. |
| 52       | `mov eax, 1`                    | It puts the number 1 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 53       | `xchg eax, [Door]`              | It swaps the number in `eax` with the number in memory at the place that is called `Door`, in one step that no other thread can interrupt. No flag changes. |
| 54       | `cmp eax, 0`                    | It compares the number in `eax` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 55       | `je .Enter_Door_Done`           | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Enter_Door_Done`. If no, it simply goes on with the next line. |
| 56       | `pause`                         | It tells the processor that this thread is waiting in a loop, so it rests for a moment. Nothing else changes. |
| 57       | `jmp .Enter_Door_Try`           | It jumps to `.Enter_Door_Try`, always, without a question. The program goes on there. No flag changes. |
| 58       | `.Enter_Door_Done:`             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Enter_Door_Done`. |
| 59       | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 69       | `Leave_Door:`                   | The function `Leave_Door` begins here. What it does: Opens the door for the next one. |
| 70       | `.Leave_Door_Open:`             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Leave_Door_Open`. |
| 71       | `mov dword [Door], 0`           | It copies the number 0 into the memory at the place that is called `Door` (4 bytes). The old number there is gone. No flag changes. |
| 72       | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 82       | `Work:`                         | The function `Work` begins here. What it does: Moves coins until the left bag is empty. |
| 83       | `.Work_Push_Registers:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Work_Push_Registers`. |
| 84       | `sub rsp, 40`                   | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 85       | `.Work_Next:`                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Work_Next`. |
| 86       | `call Enter_Door`               | It calls the function `Enter_Door`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Enter_Door`. When `Enter_Door` is done, its `ret` comes back to the next line. What `Enter_Door` does: Waits until the door is open and closes it behind itself. |
| 87       | `mov r10d, [Coins]`             | It goes to the memory at the place that is called `Coins`, reads 4 bytes and copies them into `r10d`. The memory keeps its number. The old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 88       | `cmp r10d, 0`                   | It compares the number in `r10d` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 89       | `je .Work_Empty`                | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Work_Empty`. If no, it simply goes on with the next line. |
| 90       | `dec dword [Coins]`             | It subtracts 1 from the memory at the place that is called `Coins` (4 bytes). It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 91       | `inc dword [Coins+4]`           | It adds 1 to the memory at the address of `Coins` plus 4 (4 bytes). It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 92       | `call Leave_Door`               | It calls the function `Leave_Door`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Leave_Door`. When `Leave_Door` is done, its `ret` comes back to the next line. What `Leave_Door` does: Opens the door for the next one. |
| 93       | `jmp .Work_Next`                | It jumps to `.Work_Next`, always, without a question. The program goes on there. No flag changes. |
| 94       | `.Work_Empty:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Work_Empty`. |
| 95       | `call Leave_Door`               | It calls the function `Leave_Door`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Leave_Door`. When `Leave_Door` is done, its `ret` comes back to the next line. What `Leave_Door` does: Opens the door for the next one. |
| 96       | `xor eax, eax`                  | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 97       | `.Work_Pop_Registers:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Work_Pop_Registers`. |
| 98       | `add rsp, 40`                   | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 99       | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 110      | `Start_Thread:`                 | The function `Start_Thread` begins here. What it does: Starts a function as a thread of its own. |
| 111      | `.Start_Thread_Push_Registers:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Start_Thread_Push_Registers`. |
| 112      | `sub rsp, 56`                   | It makes `rsp` 56 smaller. That takes 56 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 113      | `mov r8, rcx`                   | It copies the number in `rcx` into `r8`. `rcx` keeps its number, the old number in `r8` is gone. No flag changes. |
| 114      | `mov r9, rdx`                   | It copies the number in `rdx` into `r9`. `rdx` keeps its number, the old number in `r9` is gone. No flag changes. |
| 115      | `xor ecx, ecx`                  | It compares `ecx` with itself, bit by bit. Equal bits give 0, so `ecx` becomes 0. This is the short way to write 0 into a register. Writing to `ecx` sets the upper half of `rcx` to 0. ZF becomes 1. |
| 116      | `xor edx, edx`                  | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 117      | `mov qword [rsp+32], 0`         | It copies the number 0 into the memory at the address in `rsp` plus 32 (8 bytes). The old number there is gone. No flag changes. |
| 118      | `mov qword [rsp+40], 0`         | It copies the number 0 into the memory at the address in `rsp` plus 40 (8 bytes). The old number there is gone. No flag changes. |
| 119      | `call CreateThread`             | It calls the function `CreateThread`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `CreateThread`. When `CreateThread` is done, its `ret` comes back to the next line. What `CreateThread` does: starts a thread. |
| 120      | `.Start_Thread_Pop_Registers:`  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Start_Thread_Pop_Registers`. |
| 121      | `add rsp, 56`                   | It adds 56 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 122      | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 132      | `Wait_For:`                     | The function `Wait_For` begins here. What it does: Waits until a thread is at its end. |
| 133      | `.Wait_For_Push_Registers:`     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Wait_For_Push_Registers`. |
| 134      | `push rbx`                      | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 135      | `sub rsp, 32`                   | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 136      | `mov rbx, rcx`                  | It copies the number in `rcx` into `rbx`. `rcx` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 137      | `mov edx, FOREVER`              | It puts the number `FOREVER` (that is -1) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 138      | `call WaitForSingleObject`      | It calls the function `WaitForSingleObject`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `WaitForSingleObject`. When `WaitForSingleObject` is done, its `ret` comes back to the next line. What `WaitForSingleObject` does: waits for a thread. |
| 139      | `mov rcx, rbx`                  | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 140      | `call CloseHandle`              | It calls the function `CloseHandle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `CloseHandle`. When `CloseHandle` is done, its `ret` comes back to the next line. What `CloseHandle` does: closes a file. |
| 141      | `.Wait_For_Pop_Registers:`      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Wait_For_Pop_Registers`. |
| 142      | `add rsp, 32`                   | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 143      | `pop rbx`                       | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 144      | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 154      | `main:`                         | The function `main` begins here. What it does: Two threads move coins from the left bag to the right one. |
| 155      | `.main_Push_Registers:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 156      | `push rbx`                      | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 157      | `push r12`                      | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 158      | `sub rsp, 40`                   | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 159      | `lea rcx, [Work]`               | It works out the address of `Work` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 160      | `mov edx, 0`                    | It puts the number 0 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 161      | `call Start_Thread`             | It calls the function `Start_Thread`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Thread`. When `Start_Thread` is done, its `ret` comes back to the next line. What `Start_Thread` does: Starts a function as a thread of its own. |
| 162      | `mov rbx, rax`                  | It copies the number in `rax` into `rbx`. `rax` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 163      | `lea rcx, [Work]`               | It works out the address of `Work` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 164      | `mov edx, 1`                    | It puts the number 1 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 165      | `call Start_Thread`             | It calls the function `Start_Thread`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Thread`. When `Start_Thread` is done, its `ret` comes back to the next line. What `Start_Thread` does: Starts a function as a thread of its own. |
| 166      | `mov r12, rax`                  | It copies the number in `rax` into `r12`. `rax` keeps its number, the old number in `r12` is gone. No flag changes. |
| 167      | `mov rcx, rbx`                  | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 168      | `call Wait_For`                 | It calls the function `Wait_For`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Wait_For`. When `Wait_For` is done, its `ret` comes back to the next line. What `Wait_For` does: Waits until a thread is at its end. |
| 169      | `mov rcx, r12`                  | It copies the number in `r12` into `rcx`. `r12` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 170      | `call Wait_For`                 | It calls the function `Wait_For`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Wait_For`. When `Wait_For` is done, its `ret` comes back to the next line. What `Wait_For` does: Waits until a thread is at its end. |
| 171      | `lea rcx, [Text]`               | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 172      | `mov edx, [Coins]`              | It goes to the memory at the place that is called `Coins`, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 173      | `mov r8d, [Coins+4]`            | It goes to the memory at the address of `Coins` plus 4, reads 4 bytes and copies them into `r8d`. The memory keeps its number. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 174      | `call printf`                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 175      | `.main_Pop_Registers:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 176      | `xor eax, eax`                  | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 177      | `add rsp, 40`                   | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 178      | `pop r12`                       | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 179      | `pop rbx`                       | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 180      | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `door` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK063
PS> nasm -f win64 door.asm
PS> gcc door.obj -o door.exe
PS> gdb -q .\door.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff73b1314ef in main ()
(gdb) x/i $rip
=> 0x7ff73b1314ef <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 63 door
```

> **This program has more than one thread.** While you do one step, the other thread works, too, and the system decides who comes first. So your steps can come in another order than ours, and a loop that waits can turn more often or less often. That is not a mistake. It is exactly what this lesson is about. Go by the line that `x/i $rip` shows, and find its words in the steps of the book.

#### Step 1 of 101, line 156: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff73b1314ef <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff73b137170     140699824779632        r8  0x6bb000           7057408              * rip    0x7ff73b1314f0     <main+1>
  rbx 0x7ff73b137040     140699824779328        r9  0x6bd108           7065864                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xd4d0be2fca7f     233993009089151        cs     0x33               51
  rdx 0x6bbf20           7061280                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff73b137040    0x00007ff73b1310c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff73b131560
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff73b137040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff73b1314ef` and is now `0x7ff73b1314f0`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 13 3b f7 7f 00 00`. As a number that is `0x7ff73b137040`.

#### Step 2 of 101, line 157: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff73b1314f0 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff73b137170     140699824779632        r8  0x6bb000           7057408              * rip    0x7ff73b1314f2     <main+3>
  rbx 0x7ff73b137040     140699824779328        r9  0x6bd108           7065864                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xd4d0be2fca7f     233993009089151        cs     0x33               51
  rdx 0x6bbf20           7061280                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff73b137040
0x5ffe88:    0x00007ff73b1310c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff73b131560    0x00000000005ffedc
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff73b1314f0` and is now `0x7ff73b1314f2`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 101, line 158: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff73b1314f2 <main+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff73b137170     140699824779632        r8  0x6bb000           7057408              * rip    0x7ff73b1314f6     <main+7>
  rbx 0x7ff73b137040     140699824779328        r9  0x6bd108           7065864                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xd4d0be2fca7f     233993009089151        cs     0x33               51
  rdx 0x6bbf20           7061280                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73b137040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73b137040    0x00007ff73b1310c9
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291064 (in hex `0x5ffe78`). The processor calculates 6291064 − 40 = 6291024 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe50`. `rip` was `0x7ff73b1314f2` and is now `0x7ff73b1314f6`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 101, line 159: `lea rcx, [Work]`

*load address of the function*

```text
(gdb) x/i $rip
=> 0x7ff73b1314f6 <main+7>:    lea    rcx,[rip+0xffffffffffffff73]        # 0x7ff73b131470 <Work.Work_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff73b137170     140699824779632        r8  0x6bb000           7057408              * rip    0x7ff73b1314fd     <main+14>
  rbx 0x7ff73b137040     140699824779328        r9  0x6bd108           7065864                eflags 0x206              [ PF IF ]
* rcx 0x7ff73b131470     140699824755824        r10 0xd4d0be2fca7f     233993009089151        cs     0x33               51
  rdx 0x6bbf20           7061280                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73b137040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73b137040    0x00007ff73b1310c9
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff73b131470` goes into `rcx`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff73b131470`. `rip` was `0x7ff73b1314f6` and is now `0x7ff73b1314fd`. The instruction is 7 bytes long (`48 8d 0d 73 ff ff ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 101, line 160: `mov edx, 0`

*load the number for it*

```text
(gdb) x/i $rip
=> 0x7ff73b1314fd <main+14>:    mov    edx,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7ff73b137170     140699824779632        r8  0x6bb000           7057408              * rip    0x7ff73b131502     <main+19>
  rbx 0x7ff73b137040     140699824779328        r9  0x6bd108           7065864                eflags 0x206              [ PF IF ]
  rcx 0x7ff73b131470     140699824755824        r10 0xd4d0be2fca7f     233993009089151        cs     0x33               51
* rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73b137040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73b137040    0x00007ff73b1310c9
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `0` into `edx`. That fills 4 bytes. Before, `edx` held `0x6bbf20`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x6bbf20` and is now `0x0`. `rip` was `0x7ff73b1314fd` and is now `0x7ff73b131502`. The instruction is 5 bytes long (`ba 00 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 101, line 161: `call Start_Thread`

*start the first one*

```text
(gdb) x/i $rip
=> 0x7ff73b131502 <main+19>:    call   0x7ff73b1314a5 <Start_Thread.Start_Thread_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff73b137170     140699824779632        r8  0x6bb000           7057408              * rip    0x7ff73b1314a5     <Start_Thread.Start…
  rbx 0x7ff73b137040     140699824779328        r9  0x6bd108           7065864                eflags 0x206              [ PF IF ]
  rcx 0x7ff73b131470     140699824755824        r10 0xd4d0be2fca7f     233993009089151        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff73b131507    0x00007ff73b137040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff73b137040
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff73b131507`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Start_Thread`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff73b131502` and is now `0x7ff73b1314a5`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `07 15 13 3b f7 7f 00 00`. As a number that is `0x7ff73b131507`.

#### Step 7 of 101, line 112: `sub rsp, 56`

*32 bytes, places 5 and 6, 8 more*

```text
(gdb) x/i $rip
=> 0x7ff73b1314a5 <Start_Thread.Start_Thread_Push_Registers>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x7ff73b137170     140699824779632        r8  0x6bb000           7057408              * rip    0x7ff73b1314a9     <Start_Thread.Start…
  rbx 0x7ff73b137040     140699824779328        r9  0x6bd108           7065864              * eflags 0x202              [ IF ]
  rcx 0x7ff73b131470     140699824755824        r10 0xd4d0be2fca7f     233993009089151        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe10           0x5ffe10               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff73b137048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000002d    0x00007ff73b131507
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291016 (in hex `0x5ffe48`). The processor calculates 6291016 − 56 = 6290960 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe10`. `rip` was `0x7ff73b1314a5` and is now `0x7ff73b1314a9`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

**This page shows the steps 1 to 7 of the 101 steps of `door`.** You find all of them in the extra book [45-threads.pdf](../textbook/steps/45-threads.pdf).

The other steps follow in [Week 64a](../WEEK064/WEEK064a.md).

---

## More Programs

The extra book [45-threads.pdf](../textbook/steps/45-threads.pdf) shows the steps of the other programs of this chapter, too: `broken` (43), `fixed` (43), `loading` (70), `order` (43), `thirds` (109).

[Back to Week 63](WEEK063.md)
