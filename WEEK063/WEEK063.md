# Week 63: Threads: A Second Worker and the Lost Steps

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

By the end of this week and the next one, you will be able to:

- Start a second worker inside your program
- See with your own eyes how steps get lost
- Protect data with one single instruction
- Load a level while the game goes on

This week belongs to **Chapter 45: Several things at once: threads** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the first half of the chapter.

## Review from Week 62

Last week was about *SSE: Horizontal Sums, Measuring Speed and Data That Fits*. You should be able to explain these sentences in your own words:

- `shufps` and `movhlps` bring lanes together
- Measure before you say that something is faster
- Often memory is the limit and not the calculation
- Put data next to each other that is used together

---

Your processor has several cores. Each one can run a program of its own. But all our programs used only one. The others were bored. In this chapter one program runs in two places at the same time. It is great, and it is the most dangerous chapter of this part.

---

## Part 1: A second worker

A thread is a worker inside your program. It has a place in the code (`rip`), its own registers and its own stack. Until now each of our programs had exactly one, and it began in `main`. A program may start more of them:

![Figure](img/WEEK063-FIG01.svg)

*Every thread has its own registers and its own stack. Everything else is shared.*

**Shared memory** is the great strength of threads, because they can work on the same data. It is also the source of all trouble.

Windows has the function `CreateThread` for this. It has six parameters. We put them into a function of our own, so that we need to think about them only once:

**`WEEK063/locked.asm`**

```nasm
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
```

You give it the **address of a function** and a number. From this moment on the new thread runs this function, and your own code goes on **at the same time**. The number arrives in `rcx`, as always. When the function returns, the thread ends.

Whoever starts a worker must also wait until the work is done:

**`WEEK063/locked.asm`**

```nasm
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
```

---

## Part 2: The lost steps

Two threads count. Each one adds 1 to the same counter, a million times:

**`WEEK063/lost.asm`**

```nasm
.Work_Next:
  mov       eax, [Counter]                                      ; load the counter
  inc       eax                                                 ; add 1
  mov       [Counter], eax                                      ; store the counter
  dec       r10d                                                ; one round less
  jnz       .Work_Next                                          ; repeat for all
```

> **Stop and predict**
>
> Two times one million. What does the counter show?

**`WEEK063/lost.asm`**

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

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 lost.asm
PS> gcc lost.obj -o lost.exe
PS> .\lost.exe
counted 1005454 of 2000000
```

Nearly a million steps are gone! And if you start the program again, it is a different number. Where did they go? Adding has three steps: load, add, store. Look at what can happen if both do it at the same time:

| **Time** | **Thread 1**      | **Thread 2**      | **Counter** |
| -------- | ----------------- | ----------------- | ----------- |
| 1        | loads 5           |                   | 5           |
| 2        |                   | loads 5           | 5           |
| 3        | makes 6 out of it | makes 6 out of it | 5           |
| 4        | stores 6          |                   | 6           |
| 5        |                   | stores 6          | 6           |

**Both have counted, but the counter only went up by one.** You have probably seen this in daily life. Two people see that there is no milk, and both buy some. This mistake is called a race condition: the result depends on who is faster.

It is the meanest kind of mistake. It doesn’t happen every time. It can be gone when you look with the debugger, because then everything is slower. And it can work a thousand times on your computer, and fail on the computer of your friend.

---

## Part 3: One step that nobody can split

The three steps must become one. The processor has a word for this, `lock`:

**`WEEK063/locked.asm`**

```nasm
.Work_Next:
  lock      inc dword [Counter]                                 ; add 1 in one single step
  dec       r10d                                                ; one round less
  jnz       .Work_Next                                          ; repeat for all
```

`lock` stands in front of the instruction. It says: from loading to storing this place belongs to me alone. Such a step is called atomic, from an old Greek word for “what cannot be cut”.

**`WEEK063/locked.asm`**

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

```powershell
PS> nasm -f win64 locked.asm
PS> gcc locked.obj -o locked.exe
PS> .\locked.exe
counted 2000000 of 2000000
```

Now it is right, each time. But it is not free. The cores must agree who has the cache line, and that takes many times longer than a normal `inc`.

And without `lock`? `inc dword [Counter]` is only **one** instruction, isn’t it? Yes, but inside the core it still loads, adds and stores. With two cores steps get lost there, too.

---

## Part 4: The Programs of This Week

All programs of this chapter lie in the folder `WEEK063`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK063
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

Go to [WEEK063a.md](WEEK063a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [45-threads.pdf](../textbook/steps/45-threads.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. Threads share memory, but each has its own stack and registers.
2. Adding in memory is three steps.
3. Two threads can lose steps between them.
4. lock makes one instruction whole.

---

## Additional Resources

- [Slides of this week](WEEK063-SLIDES.pdf)
- [Every step in GDB](WEEK063a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/45-threads.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 62](../WEEK062/WEEK062.md) | [All weeks](../README.md#syllabus) | [Week 64](../WEEK064/WEEK064.md)
