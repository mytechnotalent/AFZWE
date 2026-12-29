# Week 36: Frames: Local Variables and rbp as a Fixed Point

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

- Give a function room for its own numbers
- Use `rbp` as a fixed point
- Explain how one function can change the numbers of another one
- See how a list can destroy what lies next to it

This week belongs to **Chapter 26: Frames: where a function keeps its things** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the first half of the chapter.

## Review from Week 35

Last week was about *Functions: call, ret and the Return Address*. You should be able to explain these sentences in your own words:

- `call` puts the return address on the stack and jumps
- `ret` takes it from there
- `rsp` must be where it was before you use `ret`
- A function promises what it takes, what it gives back and what it destroys
- A good function does one thing

---

A function often needs more numbers than there are free registers. It could use fixed places in `.data`. But then there is only one set of places, even if the function runs two times at once, for example when it calls itself. Better: every call gets fresh room, and gives it back at the end. You know a memory that works exactly like this.

---

## Part 1: The frame

The part of the stack that belongs to one call of a function is its frame. Think of a workbench in a shop. When a new job begins, you get an empty bench. When you are finished, the bench is cleared for the next one.

The numbers in a frame are called local variables. They exist only while the function runs.

You could find them with `rsp`, as in the last chapter: `[rsp+4]`, `[rsp+8]`. But `rsp` moves with every `push`. Then the same number would suddenly lie at `[rsp+12]`. So we want a fixed point. That is the job of the register `rbp`, the base pointer:

```nasm
  push      rbp                                                 ; push rbp to the stack
  mov       rbp, rsp                                            ; the frame begins here
  sub       rsp, 16                                             ; make room
```

These three lines are called the prologue, the words before the play. After them `rbp` doesn’t move until the function ends. The locals lie **below** it, so their distances have a minus:

![Figure](img/WEEK036-FIG01.svg)

*A frame with room for 16 bytes.*

At the end comes the epilogue. It goes back in the opposite order:

```nasm
  mov       rsp, rbp                                            ; release the room
  pop       rbp                                                 ; pop rbp from the stack
  ret                                                           ; return to caller
```

`mov rsp, rbp` releases everything at once, no matter how much it was. These two lines are so common that there is one instruction for both: `leave`. It is one byte long.

---

## Part 2: A function that uses its frame

`Show_Average` gets three numbers. It keeps the sum and the rest in its frame, because `printf` would destroy them in most registers.

**`WEEK036/average.asm`**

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
  db        "average %d, rest %d", 10, 0                        ; line for the results

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Calculates and shows the average of three numbers.
;
; @details sum lies at rbp-4 and rest at rbp-8.
;
; @param   ecx  the first number
; @param   edx  the second number
; @param   r8d  the third number
; @retval  None
;
Show_Average:
.Show_Average_Push_Registers:
  push      rbp                                                 ; push rbp to the stack
  mov       rbp, rsp                                            ; the frame begins here
  sub       rsp, 48                                             ; room for the numbers and printf
.Show_Average_Add:
  mov       [rbp-4], ecx                                        ; sum is the first number
  add       [rbp-4], edx                                        ; add the second number
  add       [rbp-4], r8d                                        ; add the third number
.Show_Average_Divide:
  mov       eax, [rbp-4]                                        ; load the sum
  xor       edx, edx                                            ; clear the upper half
  mov       ecx, 3                                              ; three numbers
  div       ecx                                                 ; eax is the average
  mov       [rbp-8], edx                                        ; keep the rest
.Show_Average_Show:
  mov       edx, eax                                            ; load the average
  mov       r8d, [rbp-8]                                        ; load the rest
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show both
.Show_Average_Pop_Registers:
  mov       rsp, rbp                                            ; release the room
  pop       rbp                                                 ; pop rbp from the stack
  ret                                                           ; return to caller

;
; @brief   Shows two averages.
;
; @details Each call gets a fresh frame.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, 10                                             ; load the first number
  mov       edx, 20                                             ; load the second number
  mov       r8d, 60                                             ; load the third number
  call      Show_Average                                        ; calculate and show
  mov       ecx, 1                                              ; load the first number
  mov       edx, 2                                              ; load the second number
  mov       r8d, 5                                              ; load the third number
  call      Show_Average                                        ; calculate and show
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 average.asm
PS> gcc average.obj -o average.exe
PS> .\average.exe
average 30, rest 0
average 2, rest 2
```

**`WEEK036/average.asm`**

```nasm
.Show_Average_Add:
  mov       [rbp-4], ecx                                        ; sum is the first number
  add       [rbp-4], edx                                        ; add the second number
  add       [rbp-4], r8d                                        ; add the third number
.Show_Average_Divide:
  mov       eax, [rbp-4]                                        ; load the sum
  xor       edx, edx                                            ; clear the upper half
  mov       ecx, 3                                              ; three numbers
  div       ecx                                                 ; eax is the average
  mov       [rbp-8], edx                                        ; keep the rest
.Show_Average_Show:
  mov       edx, eax                                            ; load the average
  mov       r8d, [rbp-8]                                        ; load the rest
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show both
.Show_Average_Pop_Registers:
  mov       rsp, rbp                                            ; release the room
  pop       rbp                                                 ; pop rbp from the stack
  ret                                                           ; return to caller
```

`[rbp-4]` is the sum and `[rbp-8]` is the rest. In other languages you would write `sum` and `rest`, and a program called compiler would choose the distances. The machine code is the same. When you see `[rbp-4]` in a debugger one day, you will know: this was somebody’s local variable.

> **Stop and predict**
>
> `main` calls `Show_Average` two times. Does the second call see the old sum of the first one?
>
> My answer: \_\_\_\_\_\_\_\_

It gets the same place on the stack, and the old numbers still lie there. But nobody reads them, because the first instruction writes a new sum. If you forget to write first, you get the old number of another function. That is the famous *uninitialized variable*, a mistake that gives a different result every day.

### `leave`: *leave*

Does two things at once: `mov rsp, rbp` and `pop rbp`. The room and the frame are gone.

**Flags it changes:** none.

**`WEEK036/steps/leave.asm`**

```nasm
  push      rbp                                                 ; keep the frame of the caller
  mov       rbp, rsp                                            ; our frame begins here
  sub       rsp, 32                                             ; make room
  leave                                                         ; take the frame down
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**       | **What it does**                                             |
| -------- | -------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `push rbp`     | It puts the number in `rbp` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 31       | `mov rbp, rsp` | It copies the number in `rsp` into `rbp`. `rsp` keeps its number, the old number in `rbp` is gone. No flag changes. |
| 32       | `sub rsp, 32`  | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 33       | `leave`        | It takes the frame down: `rsp` gets the number in `rbp`, and then the old `rbp` comes back from the stack. |
| 34       | `ret`          | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 36 leave
```

| **Step** | **Instruction** | **`rsp`** | **`rbp`** |
| -------- | --------------- | --------- | --------- |
|          | at `main`       | `S`       | `?`       |
| 1        | `push rbp`      | `S−8`     | `?`       |
| 2        | `mov rbp, rsp`  | `S−8`     | `S−8`     |
| 3        | `sub rsp, 32`   | `S−40`    | `S−8`     |
| 4        | `leave`         | `S`       | `?`       |

Step 4 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff6f9fe1458 <main+8>:  leave
(gdb) print/x $rsp
$1 = 0x5ffe60
(gdb) print/x $rbp
$2 = 0x5ffe80
(gdb) stepi

(gdb) print/x $rsp
$3 = 0x5ffe88
(gdb) print/x $rbp
$4 = 0x7ff6f9fe7048
```

**Look:** S is where `rsp` was at the beginning. The frame begins at S−8, and the room goes down to S−40. After `leave` `rsp` is at S again, and `rbp` belongs to the caller. We don’t know its number, so there is a question mark.

**In a game:** You see it at the end of functions that a compiler made.

---

## Part 3: The Programs of This Week

All programs of this chapter lie in the folder `WEEK036`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK036
```

| Program | What it does |
| --- | --- |
| [average.asm](average.asm) | A function with room of its own. |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [chain.asm](chain.asm) | Follows the frames from function to function. |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [gaps.asm](gaps.asm) | Exercise: this program has gaps in the book. *(solution of an exercise)* |
| [order.asm](order.asm) | Exercise: the lines of this program are mixed in the book. *(solution of an exercise)* |
| [route.asm](route.asm) | Solution: how many steps to the treasure? *(solution of an exercise)* |
| [swap.asm](swap.asm) | Solution: swaps two numbers of another function. *(solution of an exercise)* |
| [trace.asm](trace.asm) | Exercise: trace this program on paper. *(solution of an exercise)* |
| [trample.asm](trample.asm) | A list that grows over its neighbor. |

Build a program and run it like this:

```powershell
PS> nasm -f win64 average.asm
PS> gcc average.obj -o average.exe
PS> .\average.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK036a.md](WEEK036a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [26-frames.pdf](../textbook/steps/26-frames.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. A frame is the room of one `call` on the stack.
2. `push` `rbp` and `mov` `rbp`, `rsp` build it.
3. Local variables stand below `rbp`.
4. `leave` takes the frame down.

---

## Additional Resources

- [Slides of this week](WEEK036-SLIDES.pdf)
- [Every step in GDB](WEEK036a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/26-frames.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 35](../WEEK035/WEEK035.md) | [All weeks](../README.md#syllabus) | [Week 37](../WEEK037/WEEK037.md)
