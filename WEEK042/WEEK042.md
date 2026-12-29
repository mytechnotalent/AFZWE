# Week 42: Recursion: Functions That Call Themselves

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

- Explain how a function can call itself
- Find the smallest case and the smaller task
- Follow the way down and the way up on the stack
- Say when recursion is a good idea, and when a loop is better

This week belongs to **Chapter 30: Functions that call themselves** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 41

Last week was about *Input from the Keyboard: scanf, Lines of Text and Checking the Player*. You should be able to explain these sentences in your own words:

- `scanf` needs the address of a variable
- Its result says how many numbers it could read
- Never trust what comes from outside
- Give every read a limit
- A digit minus the code of 0 is a number

---

You stand in a long line and want to know your place in it. You could walk to the front and count. Or you ask the person in front of you: “What is your place?” They don’t know it either, so they ask the person in front of them. The question travels to the front. The first person says “One!” The next one says “Two!”, and so the answer travels back to you, and everybody only adds 1.

This is recursion: a function solves a task by calling **itself** with a smaller one.

---

## Part 1: Two things it needs

1. **A smallest case.** The first person in the line knows the answer without asking. Without it the question would travel for ever.
2. **A smaller task.** Everybody asks somebody who is **nearer to the front**. Each step must come closer to the smallest case.

Our example is the factorial. 4! is 4 × 3 × 2 × 1. It tells you in how many ways four people can sit on four chairs. But 3 × 2 × 1 is 3! already. So:

n! = n × (n − 1)! and 1! = 1

**`WEEK042/factorial.asm`**

```nasm
Factorial:
.Factorial_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, ecx                                            ; keep n
  mov       eax, 1                                              ; the answer for 1
  cmp       ebx, 1                                              ; is it the smallest case?
  jle       .Factorial_Pop_Registers                            ; yes, return at once
.Factorial_Smaller:
  lea       ecx, [rbx-1]                                        ; load n - 1
  call      Factorial                                           ; solve the smaller task
  imul      eax, ebx                                            ; multiply its answer by n
.Factorial_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller
```

**`WEEK042/factorial.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "%d! = %d", 10, 0                                   ; line for one result

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Multiplies all numbers from 1 to n.
;
; @details It calls itself with n - 1 until n is 1.
;
; @param   ecx  n
; @retval  eax  the product
;
Factorial:
.Factorial_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, ecx                                            ; keep n
  mov       eax, 1                                              ; the answer for 1
  cmp       ebx, 1                                              ; is it the smallest case?
  jle       .Factorial_Pop_Registers                            ; yes, return at once
.Factorial_Smaller:
  lea       ecx, [rbx-1]                                        ; load n - 1
  call      Factorial                                           ; solve the smaller task
  imul      eax, ebx                                            ; multiply its answer by n
.Factorial_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Shows the first six factorials.
;
; @details ebx counts from 1 to 6.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, 1                                              ; begin with 1
.main_Next:
  mov       ecx, ebx                                            ; load the number
  call      Factorial                                           ; calculate
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the number
  mov       r8d, eax                                            ; load the result
  call      printf                                              ; show it
  inc       ebx                                                 ; count
  cmp       ebx, 6                                              ; compare with the last one
  jle       .main_Next                                          ; repeat for all six
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 factorial.asm
PS> gcc factorial.obj -o factorial.exe
PS> .\factorial.exe
1! = 1
2! = 2
3! = 6
4! = 24
5! = 120
6! = 720
```

There is nothing special about the `call` in the middle. The processor doesn’t know that the function calls itself. It pushes a return address and jumps, as always.

---

## Part 2: Why the calls don’t disturb each other

`ebx` holds n. The function calls itself, and the new call writes **its** n into the same register. Is the old one lost? No, because the first instruction of every call is `push rbx`. It saves the n of the caller. When the call returns, `pop rbx` brings it back.

So all numbers lie on the stack, one frame above the other. For 3! it looks like this at the deepest point:

![Figure](img/WEEK042-FIG01.svg)

*Three calls of the same function, each with its own numbers.*

Every waiting call has its own workbench. That is the reason why local numbers must not lie in `.data`: there they would exist only once, and the calls would destroy each other’s work.

---

## Part 3: Down and up

This program shows it. It writes a line before it calls itself, and another line after it:

**`WEEK042/depth.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Down:
  db        "%*sdown %d", 10, 0                                 ; line for the way down
Text_Up:
  db        "%*sup   %d", 10, 0                                 ; line for the way up
Text_Empty:
  db        0                                                   ; a text without letters

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows a line, dives deeper, and shows another line.
;
; @details Everything behind the call waits until all deeper calls are done.
;
; @param   ecx  n
; @param   edx  spaces in front of the line
; @retval  None
;
Dive:
.Dive_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ebx, ecx                                            ; keep n
  mov       r12d, edx                                           ; keep the number of spaces
.Dive_Down:
  lea       r8, [Text_Empty]                                    ; load address of the empty text
  mov       r9d, ebx                                            ; load n
  mov       edx, r12d                                           ; load the number of spaces
  lea       rcx, [Text_Down]                                    ; load address of the line
  call      printf                                              ; show it
  cmp       ebx, 1                                              ; is this the bottom?
  jle       .Dive_Up                                            ; yes, turn around
.Dive_Deeper:
  lea       ecx, [rbx-1]                                        ; load n - 1
  lea       edx, [r12+2]                                        ; two more spaces
  call      Dive                                                ; dive deeper
.Dive_Up:
  lea       r8, [Text_Empty]                                    ; load address of the empty text
  mov       r9d, ebx                                            ; load n
  mov       edx, r12d                                           ; load the number of spaces
  lea       rcx, [Text_Up]                                      ; load address of the line
  call      printf                                              ; show it
.Dive_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Dives three levels deep.
;
; @details The first line begins at the left.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, 3                                              ; load the depth
  mov       edx, 0                                              ; no spaces
  call      Dive                                                ; begin
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 depth.asm
PS> gcc depth.obj -o depth.exe
PS> .\depth.exe
down 3
  down 2
    down 1
    up   1
  up   2
up   3
```

**`WEEK042/depth.asm`**

```nasm
.Dive_Down:
  lea       r8, [Text_Empty]                                    ; load address of the empty text
  mov       r9d, ebx                                            ; load n
  mov       edx, r12d                                           ; load the number of spaces
  lea       rcx, [Text_Down]                                    ; load address of the line
  call      printf                                              ; show it
  cmp       ebx, 1                                              ; is this the bottom?
  jle       .Dive_Up                                            ; yes, turn around
.Dive_Deeper:
  lea       ecx, [rbx-1]                                        ; load n - 1
  lea       edx, [r12+2]                                        ; two more spaces
  call      Dive                                                ; dive deeper
.Dive_Up:
  lea       r8, [Text_Empty]                                    ; load address of the empty text
  mov       r9d, ebx                                            ; load n
  mov       edx, r12d                                           ; load the number of spaces
  lea       rcx, [Text_Up]                                      ; load address of the line
  call      printf                                              ; show it
.Dive_Pop_Registers:
```

Everything **before** the inner call happens on the way down. Everything **behind** it waits, and happens on the way up, in the opposite order. This is the same rule as with the stack: last in, first out. Read the output again until you see both ways.

(The hole `%*s` takes the width from a parameter. So we can move the line to the right without a loop.)

> **Stop and predict**
>
> In `Factorial`, does the multiplication happen on the way down or on the way up?
>
> My answer: \_\_\_\_\_\_\_\_

On the way up. On the way down nobody knows a result yet. For 3! the results are 1, then 1 × 2, then 2 × 3.

---

## Part 4: The towers

Here is a riddle that is hard with loops and short with recursion. Three disks lie on place A, the largest one below. Move them to place C. You may move only one disk at a time, and never put a larger disk on a smaller one. Place B may be used in between.

![Figure](img/WEEK042-FIG02.svg)

*The towers of Hanoi with three disks.*

Don’t think about all moves. Think about the **largest** disk. It can only move if everything else is out of the way, on B. So:

1. Move the smaller tower from A to B.
2. Move the largest disk from A to C.
3. Move the smaller tower from B to C.

Steps 1 and 3 are the same riddle with one disk less! And the smallest case? A tower with no disks needs no moves.

**`WEEK042/hanoi.asm`**

```nasm
.Move_Tower_Away:
  lea       ecx, [rbx-1]                                        ; all without the largest disk
  mov       edx, r12d                                           ; from the start
  mov       r8d, r14d                                           ; to the third place
  mov       r9d, r13d                                           ; the goal is free to use
  call      Move_Tower                                          ; solve the smaller task
.Move_Tower_Disk:
  mov       edx, ebx                                            ; load the number of the disk
  mov       r8d, r12d                                           ; load the start
  mov       r9d, r13d                                           ; load the goal
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show the move
.Move_Tower_Back:
  lea       ecx, [rbx-1]                                        ; the smaller tower again
  mov       edx, r14d                                           ; from the third place
  mov       r8d, r13d                                           ; to the goal
  mov       r9d, r12d                                           ; the start is free to use
  call      Move_Tower                                          ; solve the smaller task
.Move_Tower_Pop_Registers:
```

**`WEEK042/hanoi.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "disk %d from %c to %c", 10, 0                      ; line for one move

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Moves a tower of n disks.
;
; @details First the smaller tower goes away, then the largest disk, then it returns.
;
; @param   ecx  n
; @param   edx  from
; @param   r8d  to
; @param   r9d  the third place
; @retval  None
;
Move_Tower:
.Move_Tower_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ebx, ecx                                            ; keep n
  mov       r12d, edx                                           ; keep the start
  mov       r13d, r8d                                           ; keep the goal
  mov       r14d, r9d                                           ; keep the third place
  cmp       ebx, 0                                              ; is there no disk?
  je        .Move_Tower_Pop_Registers                           ; then there is nothing to do
.Move_Tower_Away:
  lea       ecx, [rbx-1]                                        ; all without the largest disk
  mov       edx, r12d                                           ; from the start
  mov       r8d, r14d                                           ; to the third place
  mov       r9d, r13d                                           ; the goal is free to use
  call      Move_Tower                                          ; solve the smaller task
.Move_Tower_Disk:
  mov       edx, ebx                                            ; load the number of the disk
  mov       r8d, r12d                                           ; load the start
  mov       r9d, r13d                                           ; load the goal
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show the move
.Move_Tower_Back:
  lea       ecx, [rbx-1]                                        ; the smaller tower again
  mov       edx, r14d                                           ; from the third place
  mov       r8d, r13d                                           ; to the goal
  mov       r9d, r12d                                           ; the start is free to use
  call      Move_Tower                                          ; solve the smaller task
.Move_Tower_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Moves three disks from A to C.
;
; @details It needs seven moves.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, 3                                              ; three disks
  mov       edx, 'A'                                            ; from A
  mov       r8d, 'C'                                            ; to C
  mov       r9d, 'B'                                            ; B is the third place
  call      Move_Tower                                          ; begin
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 hanoi.asm
PS> gcc hanoi.obj -o hanoi.exe
PS> .\hanoi.exe
disk 1 from A to C
disk 2 from A to B
disk 1 from C to B
disk 3 from A to C
disk 1 from B to A
disk 2 from B to C
disk 1 from A to C
```

Take three coins and do it. The program is right, although nobody told it how the riddle works. That is the strange beauty of recursion: **you only solve one step, and you trust that the smaller task will be solved.**

With 3 disks there are 7 moves, with 4 disks 15, with 10 disks 1,023. Each disk more doubles the work and adds one. With 64 disks and one move per second it would take 585 billion years.

---

## Part 5: When recursion is a bad idea

The numbers 0, 1, 1, 2, 3, 5, 8, 13, 21 are famous. Each is the sum of the two before it. That sounds like a perfect recursion:

**`WEEK042/fibonacci.asm`**

```nasm
Fibonacci:
.Fibonacci_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  inc       dword [Calls]                                       ; count this call
  mov       ebx, ecx                                            ; keep n
  mov       eax, ebx                                            ; the answer for 0 and 1
  cmp       ebx, 1                                              ; is it one of them?
  jle       .Fibonacci_Pop_Registers                            ; yes, return at once
  lea       ecx, [rbx-1]                                        ; load n - 1
  call      Fibonacci                                           ; ask for the number before
  mov       r12d, eax                                           ; keep it
  lea       ecx, [rbx-2]                                        ; load n - 2
  call      Fibonacci                                           ; ask for the one before that
  add       eax, r12d                                           ; add both
.Fibonacci_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller
```

**`WEEK042/fibonacci.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

N                             equ 20                            ; which number of the row

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "number %d is %d, with %d calls", 10, 0             ; line for the result

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Calls:
  resd      1                                                   ; how often the function was called

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Each number is the sum of the two before it.
;
; @details It asks for the same numbers again and again.
;
; @param   ecx  n
; @retval  eax  number n of the row
;
Fibonacci:
.Fibonacci_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  inc       dword [Calls]                                       ; count this call
  mov       ebx, ecx                                            ; keep n
  mov       eax, ebx                                            ; the answer for 0 and 1
  cmp       ebx, 1                                              ; is it one of them?
  jle       .Fibonacci_Pop_Registers                            ; yes, return at once
  lea       ecx, [rbx-1]                                        ; load n - 1
  call      Fibonacci                                           ; ask for the number before
  mov       r12d, eax                                           ; keep it
  lea       ecx, [rbx-2]                                        ; load n - 2
  call      Fibonacci                                           ; ask for the one before that
  add       eax, r12d                                           ; add both
.Fibonacci_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Shows one number of the row and the work for it.
;
; @details A loop needs only 20 additions for the same result.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, N                                              ; load the number
  call      Fibonacci                                           ; calculate
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, N                                              ; load the number
  mov       r8d, eax                                            ; load the result
  mov       r9d, [Calls]                                        ; load the count
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 fibonacci.asm
PS> gcc fibonacci.obj -o fibonacci.exe
PS> .\fibonacci.exe
number 20 is 6765, with 21891 calls
```

21,891 calls for a sum that needs 20 additions! Why? To find number 20, it asks for 19 and 18. But 19 asks for 18 again, and both ask for 17. The same questions are asked thousands of times.

![Figure](img/WEEK042-FIG03.svg)

*Number 5 asks for number 3 two times and for number 2 three times.*

Two rules help you to choose:

- If a loop is just as easy, take the loop. It needs no stack, and it saves the calls. A factorial is better with a loop, honestly.
- If the task splits into **several** smaller ones that look the same, take recursion: towers, trees, mazes, folders inside folders, and the map of a Doom level, which is cut into two halves again and again.

> **Watch out**
>
> Each call needs room on the stack. If the smallest case is missing or never reached, the stack is full after some ten thousand calls, or some hundred thousand. You saw this crash in chapter 24. Now you know its most common reason.

---

## Part 6: The code of this lesson

**`WEEK042/factorial.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "%d! = %d", 10, 0                                   ; line for one result

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Multiplies all numbers from 1 to n.
;
; @details It calls itself with n - 1 until n is 1.
;
; @param   ecx  n
; @retval  eax  the product
;
Factorial:
.Factorial_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, ecx                                            ; keep n
  mov       eax, 1                                              ; the answer for 1
  cmp       ebx, 1                                              ; is it the smallest case?
  jle       .Factorial_Pop_Registers                            ; yes, return at once
.Factorial_Smaller:
  lea       ecx, [rbx-1]                                        ; load n - 1
  call      Factorial                                           ; solve the smaller task
  imul      eax, ebx                                            ; multiply its answer by n
.Factorial_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Shows the first six factorials.
;
; @details ebx counts from 1 to 6.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, 1                                              ; begin with 1
.main_Next:
  mov       ecx, ebx                                            ; load the number
  call      Factorial                                           ; calculate
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the number
  mov       r8d, eax                                            ; load the result
  call      printf                                              ; show it
  inc       ebx                                                 ; count
  cmp       ebx, 6                                              ; compare with the last one
  jle       .main_Next                                          ; repeat for all six
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

> **Try it**
>
> 1. Follow 3! with `gdb`. Set a breakpoint at `Factorial`, type `continue` until n is 1, and then `bt`. How often does the name appear?
> 2. Let the program go up to 13. Is the last result right? What is 13! really, and how many bits does it need?
> 3. Move four disks. Count the lines.

---

## Part 7: Common mistakes

- **The smallest case is missing**, or it stands behind the inner call.
- **The task doesn’t get smaller.** The function calls itself with the same number.
- **A number is not saved.** It lies in a volatile register, and the inner call overwrites it.
- **Trying to follow every call in your head.** Check the smallest case, check one step, and trust the rest.

See every line of the programs of this chapter at work in [WEEK042a.md](WEEK042a.md).

---

## Part 8: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Find the two parts

What is the smallest case, and what is the smaller task?

| **Task**                                | **Smallest case** | **Smaller task** |
| --------------------------------------- | ----------------- | ---------------- |
| the sum of 1 to n                       |                   |                  |
| counting the letters of a text          |                   |                  |
| 2 to the power of n                     |                   |                  |
| finding a file in a folder with folders |                   |                  |

### 2. Trace it on the stack

Draw the frames of `Factorial` for 4! at the deepest point. Then write down what `eax` holds after each `ret`.

### 3. Put the lines in order

This function adds all numbers from 1 to n. n lies in `ecx`. The label `.Sum_Done` stands before `ret`.

\_\_\_\_\_\_\_\_ `call Sum`

\_\_\_\_\_\_\_\_ `pop rcx`

\_\_\_\_\_\_\_\_ `mov eax, 0`

\_\_\_\_\_\_\_\_ `je .Sum_Done`

\_\_\_\_\_\_\_\_ `add eax, ecx`

\_\_\_\_\_\_\_\_ `cmp ecx, 0`

\_\_\_\_\_\_\_\_ `push rcx`

\_\_\_\_\_\_\_\_ `dec ecx`

### 4. Be the repair shop

The same function in another version. It crashes. The exit code is `0xC00000FD`. What is missing?

**`WEEK042/broken.asm`**

```nasm
Sum:
.Sum_Start:
  push      rcx                                                 ; keep n
  dec       ecx                                                 ; load n - 1
  call      Sum                                                 ; solve the smaller task
  pop       rcx                                                 ; get n back
  add       eax, ecx                                            ; add n to the answer
  ret                                                           ; return to caller
```

### 5. How many moves?

Without a computer: how many moves do the towers need with 5 disks? And with 6? Find the rule.

### 6. Power

Write `power.asm` with a function that calls itself. b to the power of n is b times b to the power of n − 1. And b to the power of 0 is 1. Test it with 3 to the power of 4.

### 7. For the game

Water flows through a room. Or: which places can an enemy reach? Or: the paint bucket in a drawing program. It is all the same function, and it is called *flood fill*. If a place is a free floor, fill it, and then do the same with its four neighbors: left, right, above and below. Everything else stops it.

Write `flood.asm` for this map. It lies in memory as six rows of 10 letters and a new line, so the place below is 11 bytes further on. Begin at row 1 and column 1. Which room stays dry?

\#\#\#\#\#\#\#\#\#\#<br>\#...\#....\#<br>\#...\#....\#<br>\#...\#\#\#\#\#\#<br>\#........\#<br>\#\#\#\#\#\#\#\#\#\#

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 9: Review

1. Which two things does every recursion need?
2. Where does each call keep its own n?
3. What happens on the way up, and in which order?
4. Why is the recursive Fibonacci so slow?
5. When is a loop better?
6. What happens if the smallest case is missing?
7. *Chapter 24:* What does LIFO mean?
8. *Chapter 27:* Why is `rbx` a good place for n?
9. *Chapter 21:* 13! needs 33 bits. How do you see that a result with 32 bits is wrong?

---

## Part 10: The Programs of This Week

All programs of this chapter lie in the folder `WEEK042`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK042
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [depth.asm](depth.asm) | Shows the way down and the way up. |
| [factorial.asm](factorial.asm) | A function that calls itself. |
| [fibonacci.asm](fibonacci.asm) | Counts how much work a careless recursion makes. |
| [flood.asm](flood.asm) | Solution: lets water flow through a room. *(solution of an exercise)* |
| [hanoi.asm](hanoi.asm) | Moves a tower from one place to another. |
| [order.asm](order.asm) | Exercise: the lines of this program are mixed in the book. *(solution of an exercise)* |
| [power.asm](power.asm) | Solution: 3 to the power of 4. *(solution of an exercise)* |

Build a program and run it like this:

```powershell
PS> nasm -f win64 broken.asm
PS> gcc broken.obj -o broken.exe
PS> .\broken.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK042a.md](WEEK042a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [30-recursion.pdf](../textbook/steps/30-recursion.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. Every recursion needs a smallest case.
2. Each `call` has a frame of its own.
3. The task must get smaller in each `call`.
4. Save what you need before the `call`.
5. A loop is better when it is just as simple.

---

## Glossary

|                   |                                                              |
| ----------------- | ------------------------------------------------------------ |
| **recursion**     | A function solves a task by calling itself with a smaller one. |
| **smallest case** | The case that is solved without another call.                |
| **factorial**     | The product of all numbers from 1 to n, written n!.          |
| **flood fill**    | Filling a place and everything that can be reached from it.  |

---

## Additional Resources

- [Slides of this week](WEEK042-SLIDES.pdf)
- [Every step in GDB](WEEK042a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/30-recursion.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 41](../WEEK041/WEEK041.md) | [All weeks](../README.md#syllabus) | [Week 43](../WEEK043/WEEK043.md)
