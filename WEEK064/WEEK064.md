# Week 64: Threads: Locks, Deadlocks and Loading While the Game Goes On

***

**LEGAL DISCLAIMER:**
The information, tools, and code provided in this repository and course are strictly for educational, research, and defensive purposes only.

You are explicitly prohibited from using any materials contained herein to access, test, modify, or exploit any device, network, or system that you do not own 100% or for which you do not have explicit, documented, and legally binding authorization to interact with.

By using this repository and course, you acknowledge and agree that:

1. Any illegal, unauthorized, or malicious use of this information is solely your responsibility.
2. The author(s) and contributor(s) of this repository and course shall not be held liable for any damages, legal repercussions, criminal charges, or unauthorized actions resulting from the use, misuse, or abuse of the contents herein.
3. You will comply with all applicable local, state, national, and international laws regarding cybersecurity and computer fraud.

**IF YOU DO NOT AGREE WITH THESE TERMS, DO NOT USE THIS REPOSITORY AND COURSE.**

***

## What You'll Learn This Week

By the end of this tutorial, you will be able to:

- Start a second worker inside your program
- See with your own eyes how steps get lost
- Protect data with one single instruction
- Load a level while the game goes on

This week belongs to **Chapter 45: Several things at once: threads** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the second half of the chapter.

## Review from Week 63

Last week was about *Threads: A Second Worker and the Lost Steps*. You should be able to explain these sentences in your own words:

- Threads share memory, but each has its own stack and registers
- Adding in memory is three steps
- Two threads can lose steps between them
- lock makes one instruction whole

---

## Part 1: A door for more than one step

A coin moves from the left bag to the right one. These are two changes, and between them the sum is wrong. `lock` protects one instruction only. For more we need a door: **whoever goes in closes it, and whoever comes later waits.**

You might write: if the door is open, close it. But this is asking and then acting, two steps, and two threads could both see an open door. The solution is an instruction that does both at once. `xchg` swaps a register with a place in memory, and it is always atomic, even without the word `lock`:

**`WEEK064/door.asm`**

```nasm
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
```

Read it slowly. We put a 1 into `Door`, **no matter what is there**, and get the old value. Was it 0? Then the door was open, and now we have closed it. Was it 1? Then somebody else is inside, and our 1 has changed nothing. So we try again. Opening is simple, we write a 0.

**`WEEK064/door.asm`**

```nasm
.Work_Next:
  call      Enter_Door                                          ; wait until nobody is inside
  mov       r10d, [Coins]                                       ; load the left bag
  cmp       r10d, 0                                             ; is it empty?
  je        .Work_Empty                                         ; yes, stop
  dec       dword [Coins]                                       ; take one coin
  inc       dword [Coins+4]                                     ; put it into the right bag
  call      Leave_Door                                          ; let the others in
  jmp       .Work_Next                                          ; next coin
```

**`WEEK064/door.asm`**

```nasm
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

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 door.asm
PS> gcc door.obj -o door.exe
PS> .\door.exe
left 0, right 1000000
```

Such a door is called a lock. The part between the two calls should be as short as possible, because everybody else has to wait.

> **Look deeper**
>
> Our door has a weakness: whoever waits runs in a circle and uses a whole core for nothing. For very short moments that is fine. The instruction `pause` tells the processor that we are only waiting. For longer waits you ask the system. It puts the thread to sleep and wakes it when the door opens. Windows calls this a *critical section* or an *SRW lock*.

### When everybody waits

There are two doors, A and B. Thread 1 has closed A and wants to go through B. Thread 2 has closed B and wants to go through A. Both wait for each other, for ever. This is a deadlock. The program doesn’t crash, it just stands still. The simplest rule against it: **everybody goes through the doors in the same order**, first A, then B.

### `lock`: *lock*

Not an instruction of its own, but a word in front of one. While this instruction loads, adds and stores, no other core can touch the place in memory.

**Flags it changes:** The same as the instruction behind it.

In memory:

```nasm
Counter:
  dd        5                                                   ; a number that many threads change
```

**`WEEK064/steps/lock.asm`**

```nasm
  lock      inc dword [Counter]                                 ; add 1, and nobody comes in between
  lock      inc dword [Counter]                                 ; and again
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                   | **What it does**                                             |
| -------- | -------------------------- | ------------------------------------------------------------ |
| 21       | `Counter:`                 | A name for the memory that follows. In the code, `Counter` is the address of its first byte, and `[Counter]` is what lies there. |
| 22       | `dd 5`                     | It writes a number into memory. `dd` means 4 bytes for each number. |
| 39       | `.main_Steps:`             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 40       | `lock inc dword [Counter]` | `lock` keeps all other processors away from this memory until the instruction is done. It adds 1 to the memory at the place that is called `Counter` (4 bytes). It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 41       | `lock inc dword [Counter]` | `lock` keeps all other processors away from this memory until the instruction is done. It adds 1 to the memory at the place that is called `Counter` (4 bytes). It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 42       | `ret`                      | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 64 lock
```

| **Step** | **Instruction**            | **`[Counter]`** | **`ZF`** |
| -------- | -------------------------- | --------------- | -------- |
|          | at `main`                  | `5`             | `?`      |
| 1        | `lock inc dword [Counter]` | `6`             | `0`      |
| 2        | `lock inc dword [Counter]` | `7`             | `0`      |

Step 1 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff6ae2a1450 <main>:  lock inc DWORD PTR [rip+0x1ba9]        # 0x7ff6ae2a3000 <__data_start__>
(gdb) x/1dw &Counter
0x7ff6ae2a3000 <__data_start__>:  5
(gdb) stepi

(gdb) x/1dw &Counter
0x7ff6ae2a3000 <__data_start__>:  6
```

**Look:** With one thread you see no difference to a plain `inc`. That is what makes the mistake so hard to find! Only when two threads count at the same time, the plain one loses steps.

**In a game:** Counting finished jobs of several threads.

### `xchg`: *exchange*

Swaps its two operands. If one of them is in memory, it is locked by itself, without the word `lock`.

**Flags it changes:** none.

In memory:

```nasm
Door:
  dd        0                                                   ; 0 is open, 1 is closed
```

**`WEEK064/steps/xchg.asm`**

```nasm
  mov       eax, 1                                              ; 1 means closed
  xchg      eax, [Door]                                         ; swap with the memory
  mov       eax, 1                                              ; try it again
  xchg      eax, [Door]                                         ; swap again
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**           | **What it does**                                             |
| -------- | ------------------ | ------------------------------------------------------------ |
| 21       | `Door:`            | A name for the memory that follows. In the code, `Door` is the address of its first byte, and `[Door]` is what lies there. |
| 22       | `dd 0`             | It writes a number into memory. `dd` means 4 bytes for each number. |
| 39       | `.main_Steps:`     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 40       | `mov eax, 1`       | It puts the number 1 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 41       | `xchg eax, [Door]` | It swaps the number in `eax` with the number in memory at the place that is called `Door`, in one step that no other thread can interrupt. No flag changes. |
| 42       | `mov eax, 1`       | It puts the number 1 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 43       | `xchg eax, [Door]` | It swaps the number in `eax` with the number in memory at the place that is called `Door`, in one step that no other thread can interrupt. No flag changes. |
| 44       | `ret`              | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 64 xchg
```

| **Step** | **Instruction**    | **`eax`** | **`[Door]`** |
| -------- | ------------------ | --------- | ------------ |
|          | at `main`          | `?`       | `0`          |
| 1        | `mov eax, 1`       | `1`       | `0`          |
| 2        | `xchg eax, [Door]` | `0`       | `1`          |
| 3        | `mov eax, 1`       | `1`       | `1`          |
| 4        | `xchg eax, [Door]` | `1`       | `1`          |

Step 2 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff6230c1455 <main+5>:  xchg   DWORD PTR [rip+0x1ba5],eax        # 0x7ff6230c3000 <__data_start__>
(gdb) info registers eax
eax            0x1                 1
(gdb) x/1dw &Door
0x7ff6230c3000 <__data_start__>:  0
(gdb) stepi

(gdb) info registers eax
eax            0x0                 0
(gdb) x/1dw &Door
0x7ff6230c3000 <__data_start__>:  1
```

**Look:** In step 2 the door was 0, open. Now it is 1, and `eax` has the old 0. So **we** have closed it. In step 4 `eax` gets a 1. It was already closed, and we have to wait.

**In a game:** The door that lets only one thread in.

### `pause`: *pause*

Does nothing for a very short time. It tells the core: I am only waiting in a loop.

**Flags it changes:** none.

**`WEEK064/steps/pause.asm`**

```nasm
  mov       eax, 3                                              ; rounds to wait
.main_Wait:
  pause                                                         ; rest a moment
  dec       eax                                                 ; one round less
  jnz       .main_Wait                                          ; wait again
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**         | **What it does**                                             |
| -------- | ---------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:`   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, 3`     | It puts the number 3 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `.main_Wait:`    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Wait`. |
| 32       | `pause`          | It tells the processor that this thread is waiting in a loop, so it rests for a moment. Nothing else changes. |
| 33       | `dec eax`        | It subtracts 1 from `eax` (4 bytes). Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 34       | `jnz .main_Wait` | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Wait`. If no, it simply goes on with the next line. |
| 35       | `ret`            | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 64 pause
```

| **Step** | **Instruction**  | **`eax`** | **`ZF`** |
| -------- | ---------------- | --------- | -------- |
|          | at `main`        | `?`       | `?`      |
| 1        | `mov eax, 3`     | `3`       | `?`      |
| 2        | `pause`          | `3`       | `?`      |
| 3        | `dec eax`        | `2`       | `0`      |
| 4        | `jnz .main_Wait` | `2`       | `0`      |
| 5        | `pause`          | `2`       | `0`      |
| 6        | `dec eax`        | `1`       | `0`      |
| 7        | `jnz .main_Wait` | `1`       | `0`      |
| 8        | `pause`          | `1`       | `0`      |
| 9        | `dec eax`        | `0`       | `1`      |
| 10       | `jnz .main_Wait` | `0`       | `1`      |

Step 2 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff6c32b1455 <main.main_Wait>:  pause
(gdb) info registers eax
eax            0x3                 3
(gdb) stepi

(gdb) info registers eax
eax            0x3                 3
```

**Look:** No register and no flag changes. The core saves power, and another thread on the same core gets more time.

**In a game:** In the loop in front of a closed door.

---

## Part 2: The best lock is no lock

The fastest solution is to share nothing. Two threads add two million numbers. Each one takes one half and has **a sum of its own**. Only at the end, when both are done, are the two sums added:

**`WEEK064/halves.asm`**

```nasm
Work:
.Work_Start:
  mov       r11d, ecx                                           ; keep the number of the half
  imul      r10d, ecx, HALF                                     ; here begins this half
  mov       r9d, HALF                                           ; so many numbers
  xor       eax, eax                                            ; nothing is added yet
.Work_Next:
  add       rax, r10                                            ; add one number
  inc       r10d                                                ; go to the next one
  dec       r9d                                                 ; one number less
  jnz       .Work_Next                                          ; repeat for all
  lea       r10, [Sums]                                         ; load address of the sums
  mov       [r10+r11*8], rax                                    ; store our own sum
  xor       eax, eax                                            ; load 0, all is well
  ret                                                           ; the thread ends here
```

**`WEEK064/halves.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern CloseHandle                                              ; closes a file
extern CreateThread                                             ; starts a thread
extern printf                                                   ; writes text on the screen
extern WaitForSingleObject                                      ; waits for a thread

global main                                                     ; let the linker see main

HALF                          equ 1000000                       ; numbers for each thread
FOREVER                       equ -1                            ; wait without a limit

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Sums:
  dq        0, 0                                                ; one sum for each thread
Text:
  db        "sum %lld", 10, 0                                   ; line for the result

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds one half of the numbers.
;
; @details Half 0 begins at 0, half 1 begins in the middle.
;
; @param   rcx  number of the half
; @retval  eax  0
;
Work:
.Work_Start:
  mov       r11d, ecx                                           ; keep the number of the half
  imul      r10d, ecx, HALF                                     ; here begins this half
  mov       r9d, HALF                                           ; so many numbers
  xor       eax, eax                                            ; nothing is added yet
.Work_Next:
  add       rax, r10                                            ; add one number
  inc       r10d                                                ; go to the next one
  dec       r9d                                                 ; one number less
  jnz       .Work_Next                                          ; repeat for all
  lea       r10, [Sums]                                         ; load address of the sums
  mov       [r10+r11*8], rax                                    ; store our own sum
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
; @brief   Adds the numbers from 0 to 1999999 in two halves.
;
; @details Each thread has a sum of its own, so nobody has to wait.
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
  mov       rdx, [Sums]                                         ; load the first sum
  add       rdx, [Sums+8]                                       ; add the second one
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 halves.asm
PS> gcc halves.obj -o halves.exe
PS> .\halves.exe
sum 1999999000000
```

Nobody waits for anybody. Whenever you can split work like this, do it.

---

## Part 3: The code of this lesson

**`WEEK064/locked.asm`**

```nasm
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

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

> **Try it**
>
> 1. Start `lost` ten times and write down the numbers. Which one is the smallest?
> 2. Let each thread of `lost` count only to 100. Are steps lost now? Why does this make the mistake more dangerous?
> 3. Replace the three lines in `lost` with `inc dword [Counter]`, without `lock`. What happens?

---

## Part 4: Common mistakes

- **`main` ends before the threads.** Then the program is over, and all threads are gone with it. Wait for each one.
- **The answer is read too early.** Starting a thread doesn’t mean that it is done.
- **One door is forgotten.** A lock only helps if **every** place in the program uses it.
- **Leaving without opening the door.** Every way out of the protected part must open it.

See every line of the programs of this chapter at work in [WEEK064a.md](WEEK064a.md).

---

## Part 5: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Shared or not?

Two threads run the same function. Which of these do they share? `eax`, a dword in `.data`, a room from `malloc` whose address both know, a local variable on the stack, the code

### 2. Play the processor

The counter is 10. Both threads run `mov eax, [Counter]`, `add eax, 5`, `mov [Counter], eax`. Which two results are possible? Write an order of steps for each one.

### 3. Put the lines in order

Start a thread and wait for it.

```nasm
[  ]  mov       rbx, rax
[  ]  call      Wait_For
[  ]  lea       rcx, [Work]
[  ]  call      Start_Thread
[  ]  mov       rcx, rbx
[  ]  mov       edx, 0
```

### 4. Be the repair shop

The thread calculates the answer 42. But the program shows 0. Which lines must change places?

**`WEEK064/broken.asm`**

```nasm
  call      Start_Thread                                        ; start it
  mov       rbx, rax                                            ; keep its name
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, [Answer]                                       ; load the answer
  call      printf                                              ; show it
  mov       rcx, rbx                                            ; load its name
  call      Wait_For                                            ; wait for its end
```

### 5. Find the deadlock

Thread 1 closes door A, then door B. Thread 2 closes door B, then door A. Write an order of steps after which both wait for ever. Then change one line of the story so that it can never happen.

### 6. A door for guests

A room has space for three guests. In place of 0 and 1 the door holds the number of free places. Describe with words what `Enter` and `Leave` must do. Which steps must be atomic?

### 7. Three workers

Change `halves` into `thirds.asm` with three threads and 3,000,000 numbers. Which lines change, and which stay as they are?

### 8. For the game

Loading a big level takes a while. If the game does nothing else in this time, the picture stands still, and the player thinks it has crashed. So a thread loads the level, while `main` goes on drawing. In `loading.asm` the thread stores the level, and then it sets `Ready` to 1. `main` draws until `Ready` is 1. Why must the thread store `Ready` **last**? What could the player see otherwise?

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 6: Review

1. What does every thread have for itself?
2. What is a race condition?
3. Which three steps are hidden in `inc dword [Counter]`?
4. What does `lock` do?
5. Why does `Enter_Door` use `xchg` and not `cmp`?
6. What is a deadlock?
7. *Chapter 10:* What do the cores have to agree about?
8. *Chapter 26:* Why are local variables safe from other threads?
9. *Chapter 36:* Which instruction loads the address of a function?

---

## Part 7: The Programs of This Week

All programs of this chapter lie in the folder `WEEK064`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK064
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [door.asm](door.asm) | A lock made of one instruction. |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [halves.asm](halves.asm) | Two threads share the work. |
| [loading.asm](loading.asm) | Solution: the game goes on while a level is loaded. *(solution of an exercise)* |
| [locked.asm](locked.asm) | Two threads count, and no step gets lost. |
| [lost.asm](lost.asm) | Two threads count, and some steps get lost. |
| [order.asm](order.asm) | Exercise: the lines of this program are mixed in the book. *(solution of an exercise)* |
| [thirds.asm](thirds.asm) | Three threads share the work. *(solution of an exercise)* |

Build a program and run it like this:

```powershell
PS> nasm -f win64 broken.asm
PS> gcc broken.obj -o broken.exe
PS> .\broken.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK064a.md](WEEK064a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [45-threads.pdf](../textbook/steps/45-threads.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. A lock lets only one thread through the door.
2. Always give the lock back.
3. The best lock is no lock.
4. Loading in the background keeps the game smooth.

---

## Glossary

|                    |                                                              |
| ------------------ | ------------------------------------------------------------ |
| **thread**         | A worker inside a program, with its own registers and stack. |
| **race condition** | The result depends on who is faster.                         |
| **atomic**         | Nobody can come in between.                                  |
| **lock**           | A door that lets only one thread in.                         |
| **deadlock**       | Threads that wait for each other for ever.                   |

---

## Additional Resources

- [Slides of this week](WEEK064-SLIDES.pdf)
- [Every step in GDB](WEEK064a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/45-threads.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 63](../WEEK063/WEEK063.md) | [All weeks](../README.md#syllabus) | [Week 65](../WEEK065/WEEK065.md)
