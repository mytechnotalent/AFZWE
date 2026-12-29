# Week 44: Finding Mistakes Like a Professional: Seven Steps and Three Cases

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

- Find a mistake with seven steps, and not by luck
- Stop a program exactly in the round that interests you
- Catch the instruction that changes a register
- Write a program that tests your program

This week belongs to **Chapter 32: Finding mistakes like a professional** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 43

Last week was about *Project: Guess the Number, Your First Complete Game*. You should be able to explain these sentences in your own words:

- Plan before you write
- Build in small steps that always run
- Random numbers of a computer are calculated
- The clock is a good seed
- Seven questions are enough for one hundred numbers

---

Everybody makes mistakes. People who have programmed for thirty years make them every day. The difference is not that they make fewer. It is that they find them faster, because they have a method.

---

## Part 1: What not to do

You change a line, because it looks suspicious. Still wrong. You change another one, and one more. After an hour the program is different in ten places, the first mistake is still there, and there are two new ones.

The mistake is not in the code only. It is also in your head. **You believe something about the program that is not true.** Changing lines doesn’t help until you know which belief is wrong.

---

## Part 2: Seven steps

|     | **Step**              | **What it means**                                            |
| --- | --------------------- | ------------------------------------------------------------ |
| 1   | Make it happen again. | Find an input for which it goes wrong every time. What you can’t repeat, you can’t examine. |
| 2   | Make it small.        | Remove everything that is not needed for the mistake. Three numbers and not three hundred. |
| 3   | Say what you expect.  | Write the right numbers on paper, before you look.           |
| 4   | Look.                 | Find the first moment at which reality differs from your paper. |
| 5   | Explain it.           | Say in one sentence what goes wrong and why. Before you know that, change nothing. |
| 6   | Repair one thing.     | Only one. Then test again. If it didn’t help, take it back.  |
| 7   | Keep the test.        | The next mistake is born when you repair or extend something. |

Step 4 is the heart. In chapter 18 you learned to walk with `stepi`. For a loop with a thousand rounds that is no fun. So here are better tools.

---

## Part 3: Case 1: the treasure

Five heaps of coins: 10, 20, 30, 40 and 50. Together that is 150. The program counts 1,150.

**`WEEK044/treasure.asm`**

```nasm
Coins:
  dd        10, 20, 30, 40, 50                                  ; five heaps of coins
Trap:
  dd        1000                                                ; something else, behind the coins
```

**`WEEK044/treasure.asm`**

```nasm
  push      rbx                                                 ; push rbx to the stack
  lea       rbx, [Coins]                                        ; load address of the first heap
  xor       eax, eax                                            ; nothing is counted yet
  xor       ecx, ecx                                            ; begin with the first heap
.main_Next:
  add       eax, [rbx+rcx*4]                                    ; add one heap
  inc       ecx                                                 ; go to the next heap
  cmp       ecx, 5                                              ; compare with the number of heaps
  jle       .main_Next                                          ; repeat for all heaps
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

**Expect.** `eax` should be 10, 30, 60, 100, 150 after the five rounds. We want to look when all five are done, so when `ecx` is 5. A breakpoint can have a condition. Then the debugger only stops if it is true:

```powershell
PS> gdb -q treasure.exe
(gdb) break main.main_Next
(gdb) run
(gdb) condition 1 $ecx == 5
(gdb) continue
Breakpoint 1, 0x00007ff76a85145c in main.main_Next ()
(gdb) info registers eax ecx
eax            0x96                150
ecx            0x5                 5
```

(The debugger calls our label `.main_Next` by its full name, `main.main_Next`. The 1 is the number of the breakpoint.)

**Look.** 150 is right! But the program stands at the beginning of the loop with `ecx` = 5. So there will be another round, a sixth one. What will it add?

```powershell
(gdb) x/6dw $rbx
0x7ff76a853000 <__data_start__>:     10  20  30  40
0x7ff76a853010 <__data_start__+16>:  50  1000
```

**Explain.** The loop reads a number behind the list. The reason is `jle`: with a start at 0 it needs `jl`. It is the off-by-one error from chapter 23, and you found it without guessing.

---

## Part 4: Case 2: who changes my register?

This program should make three sounds. It never ends.

**`WEEK044/beeps.asm`**

```nasm
main:
.main_Start:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       r10d, 0                                             ; no beep yet
.main_Next:
  call      Beep                                                ; make a sound
  inc       r10d                                                ; count it
  cmp       r10d, 3                                             ; compare with the count
  jl        .main_Next                                          ; repeat until all are done
  mov       eax, r10d                                           ; load the count
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

`r10d` counts the sounds. **Expect:** 0, 1, 2, 3. If it doesn’t get there, somebody else must change it. But who? The debugger can watch a register and stop at every change:

```powershell
(gdb) break main
(gdb) run
(gdb) watch $r10d
(gdb) continue
(gdb) continue
Watchpoint 2: $r10d
Old value = 0
New value = 5
0x00007ff7dfc31456 in Beep.Beep_Next ()
```

There is the culprit, caught in the act. The function `Beep` writes a 5 into `r10d` for its own work. Is `Beep` guilty? No! `r10` is volatile, and every function may use it. **`main`** broke the contract from chapter 27, because it kept something important there.

`watch` works with memory too: `watch *(int*)&Lives` stops when the number with the name `Lives` changes. In a large program this one command can save you a whole day.

---

## Part 5: Case 3: it crashes

**`WEEK044/pointer.asm`**

```nasm
Lives:
  dd        5                                                   ; lives of the player
Where:
  dq        Lives                                               ; address of the lives
```

**`WEEK044/pointer.asm`**

```nasm
  mov       ecx, [Where]                                        ; load the address of the lives
  mov       eax, [rcx]                                          ; load the lives
  ret                                                           ; return to Windows
```

A crash is a friendly mistake: it tells you where it is.

```powershell
(gdb) run
Thread 1 received signal SIGSEGV, Segmentation fault.
0x00007ff777231456 in main ()
(gdb) x/i $rip
=> 0x7ff777231456 <main+6>:    mov    (%rcx),%eax
(gdb) info registers rcx
rcx            0x77233000          1998794752
(gdb) print &Lives
$1 = (<data variable, no debug info> *) 0x7ff777233000 <__data_start__>
```

(Here `gdb` writes the instruction in another style. `mov (%rcx),%eax` is our `mov eax, [rcx]`. The command `set disassembly-flavor intel` changes that.)

Compare the two addresses. `rcx` holds `0x77233000`, but `Lives` lies at `0x7ff777233000`. **The front is missing.** Only 32 bits arrived. And there is the reason: `mov ecx, [Where]` loads a dword, and an address has 64 bits.

| **Address at a crash**    | **What it often means**                                      |
| ------------------------- | ------------------------------------------------------------ |
| 0 or a very small number  | Nobody has stored an address yet, or a number was used as an address. |
| half of an address        | A register with 32 bits was used for it.                     |
| `0x0A6F6C6C6548...`       | Letters! Text was written over an address.                   |
| an address near the stack | Too many `push`, or a list in a frame was too long.          |

---

## Part 6: Talking programs

Sometimes the debugger is not the right tool, for example if the mistake only appears after ten minutes of a game. Then let the program talk. Write a line with `printf` at important places: *I am in Walk, the room is 3*. That is old, simple and good. Take the lines out when you are finished.

---

## Part 7: A program that tests your program

You have repaired `Clamp`. How do you know that it is right now? And that it is still right next week? You could try some numbers by hand, every time. Or you write it down once:

**`WEEK044/tests.asm`**

```nasm
Examples:
  dd        50, 0, 100, 50                                      ; a number in between
  dd        -1, 0, 100, 0                                       ; one below the lower limit
  dd        0, 0, 100, 0                                        ; exactly the lower limit
  dd        100, 0, 100, 100                                    ; exactly the upper limit
  dd        101, 0, 100, 100                                    ; one above the upper limit
```

Each line is one example: the input, the two limits, and **the answer that you expect**. The program calls the function for each line and compares:

**`WEEK044/tests.asm`**

```nasm
.main_Next:
  mov       ecx, [rbx]                                          ; load the input
  mov       edx, [rbx+4]                                        ; load the lower limit
  mov       r8d, [rbx+8]                                        ; load the upper limit
  call      Clamp                                               ; try it
  cmp       eax, [rbx+12]                                       ; compare with the right answer
  je        .main_Good                                          ; branch if they are equal
  inc       r13d                                                ; count the mistake
  lea       rcx, [Text_Bad]                                     ; load address of the line
  mov       edx, [rbx]                                          ; load the input
  mov       r8d, eax                                            ; load the wrong answer
  call      printf                                              ; show it
.main_Good:
  add       rbx, SIZE                                           ; go to the next example
  dec       r12d                                                ; one example less
  jnz       .main_Next                                          ; repeat for all examples
```

**`WEEK044/tests.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

COUNT                         equ 5                             ; number of examples
SIZE                          equ 16                            ; bytes of one example

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Examples:
  dd        50, 0, 100, 50                                      ; a number in between
  dd        -1, 0, 100, 0                                       ; one below the lower limit
  dd        0, 0, 100, 0                                        ; exactly the lower limit
  dd        100, 0, 100, 100                                    ; exactly the upper limit
  dd        101, 0, 100, 100                                    ; one above the upper limit
Text_Bad:
  db        "Clamp(%d) gives %d", 10, 0                         ; line for a mistake
Text_Done:
  db        "%d tests, %d mistakes", 10, 0                      ; last line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Keeps a number between two limits.
;
; @details It changes only eax.
;
; @param   ecx  the number
; @param   edx  the lower limit
; @param   r8d  the upper limit
; @retval  eax  the number inside the limits
;
Clamp:
.Clamp_Start:
  mov       eax, ecx                                            ; begin with the number
.Clamp_Lower:
  cmp       eax, edx                                            ; compare with the lower limit
  jge       .Clamp_Upper                                        ; branch if it is not too small
  mov       eax, edx                                            ; take the lower limit
.Clamp_Upper:
  cmp       eax, r8d                                            ; compare with the upper limit
  jle       .Clamp_Done                                         ; branch if it is not too large
  mov       eax, r8d                                            ; take the upper limit
.Clamp_Done:
  ret                                                           ; return to caller

;
; @brief   Compares every result with the one that we expect.
;
; @details An example has four numbers: input, two limits and the right answer.
;
; @param   None
; @retval  eax  how many mistakes
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Examples]                                     ; load address of the first example
  mov       r12d, COUNT                                         ; load the number of examples
  mov       r13d, 0                                             ; no mistake yet
.main_Next:
  mov       ecx, [rbx]                                          ; load the input
  mov       edx, [rbx+4]                                        ; load the lower limit
  mov       r8d, [rbx+8]                                        ; load the upper limit
  call      Clamp                                               ; try it
  cmp       eax, [rbx+12]                                       ; compare with the right answer
  je        .main_Good                                          ; branch if they are equal
  inc       r13d                                                ; count the mistake
  lea       rcx, [Text_Bad]                                     ; load address of the line
  mov       edx, [rbx]                                          ; load the input
  mov       r8d, eax                                            ; load the wrong answer
  call      printf                                              ; show it
.main_Good:
  add       rbx, SIZE                                           ; go to the next example
  dec       r12d                                                ; one example less
  jnz       .main_Next                                          ; repeat for all examples
  lea       rcx, [Text_Done]                                    ; load address of the line
  mov       edx, COUNT                                          ; load the number of tests
  mov       r8d, r13d                                           ; load the mistakes
  call      printf                                              ; show it
.main_Pop_Registers:
  mov       eax, r13d                                           ; load the mistakes
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 tests.asm
PS> gcc tests.obj -o tests.exe
PS> .\tests.exe
5 tests, 0 mistakes
```

This is an automatic test. It takes a second to run, and you can run it after every change. Look which examples were chosen: one in the middle, both limits exactly, and one step outside on both sides. **Mistakes live at the edges.** Ten more numbers from the middle would not find anything new.

`main` returns the number of mistakes. 0 means that all is well. So another program can check it, too. That is exactly how the programs of this book are tested: a small tool builds all of them, runs them, and compares what they write and what they give back.

> **Look deeper**
>
> Tests can show that there is a mistake. They can never show that there is none, because you can’t try everything. A function with two dwords has more possible inputs than a computer can try in your lifetime. That is why understanding comes first and testing second.

---

## Part 8: The code of this lesson

**`WEEK044/tests.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

COUNT                         equ 5                             ; number of examples
SIZE                          equ 16                            ; bytes of one example

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Examples:
  dd        50, 0, 100, 50                                      ; a number in between
  dd        -1, 0, 100, 0                                       ; one below the lower limit
  dd        0, 0, 100, 0                                        ; exactly the lower limit
  dd        100, 0, 100, 100                                    ; exactly the upper limit
  dd        101, 0, 100, 100                                    ; one above the upper limit
Text_Bad:
  db        "Clamp(%d) gives %d", 10, 0                         ; line for a mistake
Text_Done:
  db        "%d tests, %d mistakes", 10, 0                      ; last line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Keeps a number between two limits.
;
; @details It changes only eax.
;
; @param   ecx  the number
; @param   edx  the lower limit
; @param   r8d  the upper limit
; @retval  eax  the number inside the limits
;
Clamp:
.Clamp_Start:
  mov       eax, ecx                                            ; begin with the number
.Clamp_Lower:
  cmp       eax, edx                                            ; compare with the lower limit
  jge       .Clamp_Upper                                        ; branch if it is not too small
  mov       eax, edx                                            ; take the lower limit
.Clamp_Upper:
  cmp       eax, r8d                                            ; compare with the upper limit
  jle       .Clamp_Done                                         ; branch if it is not too large
  mov       eax, r8d                                            ; take the upper limit
.Clamp_Done:
  ret                                                           ; return to caller

;
; @brief   Compares every result with the one that we expect.
;
; @details An example has four numbers: input, two limits and the right answer.
;
; @param   None
; @retval  eax  how many mistakes
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Examples]                                     ; load address of the first example
  mov       r12d, COUNT                                         ; load the number of examples
  mov       r13d, 0                                             ; no mistake yet
.main_Next:
  mov       ecx, [rbx]                                          ; load the input
  mov       edx, [rbx+4]                                        ; load the lower limit
  mov       r8d, [rbx+8]                                        ; load the upper limit
  call      Clamp                                               ; try it
  cmp       eax, [rbx+12]                                       ; compare with the right answer
  je        .main_Good                                          ; branch if they are equal
  inc       r13d                                                ; count the mistake
  lea       rcx, [Text_Bad]                                     ; load address of the line
  mov       edx, [rbx]                                          ; load the input
  mov       r8d, eax                                            ; load the wrong answer
  call      printf                                              ; show it
.main_Good:
  add       rbx, SIZE                                           ; go to the next example
  dec       r12d                                                ; one example less
  jnz       .main_Next                                          ; repeat for all examples
  lea       rcx, [Text_Done]                                    ; load address of the line
  mov       edx, COUNT                                          ; load the number of tests
  mov       r8d, r13d                                           ; load the mistakes
  call      printf                                              ; show it
.main_Pop_Registers:
  mov       eax, r13d                                           ; load the mistakes
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

> **Try it**
>
> 1. Build a mistake into `Clamp`: change `jle` to `jl`. Do the tests find it? Change `jge` to `jg`. And now? Think about why nothing happens.
> 2. Change `jge` to `jae`, the question without a sign. Which example finds it?
> 3. Add two examples of your own. One of them should have limits below zero.

---

## Part 9: Common mistakes

- **Changing something before you understand it.**
- **Changing two things at once.** If it works then, you don’t know why.
- **Not reading the message.** It names the file, the line and often the reason. Read the **first** message, because the others are often only its children.
- **“It can’t be here.”** It is always there where it can’t be. Otherwise you would have found it already.

See every line of the programs of this chapter at work in [WEEK044a.md](WEEK044a.md).

---

## Part 10: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

These are your patients. Use the seven steps. Write down for each one: what you expected, what you saw first that was different, and your explanation in one sentence. Only then repair it.

### 1. Three drinks

Three times 250 cents should be 750. The machine shows 238.

**`WEEK044/price.asm`**

```nasm
  mov       al, 250                                             ; load the price
  mov       cl, 3                                               ; load how many
  mul       cl                                                  ; multiply
  movzx     eax, al                                             ; copy the result
  ret                                                           ; return to Windows
```

### 2. The slow snail

A speed of −8 should be halved, and then 10 added. That is 6. The exit code is 2,147,483,654.

**`WEEK044/half.asm`**

```nasm
  mov       eax, -8                                             ; load the speed
  shr       eax, 1                                              ; halve it
  add       eax, 10                                             ; add the place
  ret                                                           ; return to Windows
```

### 3. The highest number

Which is the highest of −9, −3 and −7? The program adds 100 at the end, so it should give 97. It gives 100.

**`WEEK044/highest.asm`**

```nasm
  lea       rdx, [Highest_Data]                                 ; load address of the list
  mov       eax, 0                                              ; begin with 0
  xor       ecx, ecx                                            ; begin with the first one
.main_Next:
  cmp       [rdx+rcx*4], eax                                    ; compare with the highest so far
  jle       .main_Skip                                          ; branch if it is not higher
  mov       eax, [rdx+rcx*4]                                    ; keep it
.main_Skip:
  inc       ecx                                                 ; go to the next one
  cmp       ecx, 3                                              ; compare with the count
  jl        .main_Next                                          ; repeat for all
  add       eax, 100                                            ; make the answer easy to read
  ret                                                           ; return to Windows
```

### 4. Twins

10 + 8 + 6 + 4 + 2 is 30. The program gives 1. There are **two** mistakes. If you repair the first one, the result is still wrong, but different. That is progress!

**`WEEK044/twins.asm`**

```nasm
  mov       ecx, 10                                             ; begin with 10
.main_Next:
  xor       eax, eax                                            ; nothing is added yet
  add       eax, ecx                                            ; add the number
  dec       ecx                                                 ; go to the next even number
  jnz       .main_Next                                          ; repeat until it is 0
  ret                                                           ; return to Windows
```

### 5. Repair the cases

Repair `treasure`, `beeps` and `pointer` from this chapter. In `beeps` you must also keep the promise to the caller of `main`.

### 6. Read the address

Four programs crashed. What do you suspect?

| **Address in the register**                     | **Suspicion** |
| ----------------------------------------------- | ------------- |
| `0x0`                                           |               |
| `0x7`                                           |               |
| `0x65646F6373696400`                            |               |
| `0xF7A53000`, but it should be `0x7FF6F7A53000` |               |

### 7. Tests for your own function

Take `Distance` from chapter 25. Write a list of examples and a program that tests them. Which edges does this function have?

### 8. For the game

The player sometimes gets stuck in a wall. A friend writes to you: “Your game is broken!!!” Write down five questions that you would ask this friend, so that you can do step 1. Then write how a perfect report of a mistake would look.

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 11: Review

1. Why is it bad to change several things at once?
2. What does `condition 1 $ecx == 5` do?
3. Which command finds out who changes a register?
4. What do you suspect if an address has only 8 hex digits and not 12?
5. Why do we test exactly at the limits?
6. What can tests never show?
7. *Chapter 21:* What is the difference between `shr` and `sar`?
8. *Chapter 19:* How many bytes does an address have?
9. *Chapter 26:* What lies behind the locals of a function, at higher addresses?

---

## Part 12: The Programs of This Week

All programs of this chapter lie in the folder `WEEK044`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK044
```

| Program | What it does |
| --- | --- |
| [beeps.asm](beeps.asm) | Exercise: this program has a mistake. Find it. |
| [beeps_fixed.asm](beeps_fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [counted.asm](counted.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [half.asm](half.asm) | Exercise: this program has a mistake. Find it. *(solution of an exercise)* |
| [half_fixed.asm](half_fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [highest.asm](highest.asm) | Exercise: this program has a mistake. Find it. *(solution of an exercise)* |
| [highest_fixed.asm](highest_fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [pointer.asm](pointer.asm) | Exercise: this program has a mistake. Find it. |
| [pointer_fixed.asm](pointer_fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [price.asm](price.asm) | Exercise: this program has a mistake. Find it. *(solution of an exercise)* |
| [price_fixed.asm](price_fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [tests.asm](tests.asm) | Tests the function Clamp with a list of examples. |
| [treasure.asm](treasure.asm) | Exercise: this program has a mistake. Find it. |
| [twins.asm](twins.asm) | Exercise: this program has a mistake. Find it. *(solution of an exercise)* |
| [twins_fixed.asm](twins_fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |

Build a program and run it like this:

```powershell
PS> nasm -f win64 beeps.asm
PS> gcc beeps.obj -o beeps.exe
PS> .\beeps.exe
```

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK044a.md](WEEK044a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [32-bugs.pdf](../textbook/steps/32-bugs.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. Make the mistake happen again before you repair it.
2. Look at the facts, do not guess.
3. break with if stops in the right round.
4. watch stops when a register or a byte changes.
5. A test finds the same mistake again tomorrow.

---

## Glossary

|                    |                                                              |
| ------------------ | ------------------------------------------------------------ |
| **condition**      | A question that a breakpoint asks before it stops.           |
| **watchpoint**     | It stops the program when a register or a place in memory changes. |
| **automatic test** | A program that checks another one with examples.             |

---

## Additional Resources

- [Slides of this week](WEEK044-SLIDES.pdf)
- [Every step in GDB](WEEK044a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/32-bugs.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 43](../WEEK043/WEEK043.md) | [All weeks](../README.md#syllabus) | [Week 45](../WEEK045/WEEK045.md)
