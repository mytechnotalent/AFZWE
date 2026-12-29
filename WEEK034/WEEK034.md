# Week 34: The Stack: Your Own Room and Stack Overflow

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

- Say exactly what `push` and `pop` do, byte by byte
- Use the stack to keep numbers safe and to turn an order around
- Make room on the stack for your own data
- Explain what a stack overflow is

This week belongs to **Chapter 24: The stack, byte by byte** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the second half of the chapter.

## Review from Week 33

Last week was about *The Stack: push and pop, Byte by Byte*. You should be able to explain these sentences in your own words:

- `push` makes `rsp` 8 smaller and then writes
- `pop` reads and then makes `rsp` 8 larger
- The last thing in is the first thing out
- Every `push` needs its `pop`

---

## Part 1: Room without push

For several numbers you don’t have to push each one. Move `rsp` yourself, and you own the bytes that lie between the old and the new place:

**`WEEK034/room.asm`**

```nasm
  sub       rsp, 16                                             ; make room for 16 bytes
  mov       dword [rsp], 30                                     ; store the first number
  mov       dword [rsp+4], 12                                   ; store the second number
  mov       eax, [rsp]                                          ; load the first number
  add       eax, [rsp+4]                                        ; add the second number
  add       rsp, 16                                             ; give the room back
  ret                                                           ; return to Windows
```

`[rsp+4]` means: the address in `rsp`, plus 4. The second number lies 4 bytes above the first one, because a dword has 4 bytes. This room costs one single instruction, no matter if you take 16 bytes or 16,000. It is the fastest memory that you can get: it is almost always in the cache, because it was used a moment ago.

But it contains whatever was there before. **Fresh room on the stack is not zero.** It is full of old numbers. Always write before you read.

> **Watch out**
>
> **Everything that you take must be given back before `ret`.** Same number of `push` and `pop`, same number after `sub rsp` and `add rsp`. `ret` takes the top of the stack as an address and goes there, no matter what it is. If one number too many lies there, the processor jumps to this number.

---

## Part 2: When it is full

The stack of a program has a fixed size. On Windows it is 1 MiB if you don’t ask for more; GCC asks for 2 MiB. That is a lot for numbers, and very little for pictures. One picture of a screen with 1,920 times 1,080 points needs 8 MB. So large things belong on the heap, and you will learn that in chapter 38.

This program pushes without end:

**`WEEK034/overflow.asm`**

```nasm
.main_Next:
  push      rax                                                 ; put 8 bytes on the stack
  jmp       .main_Next                                          ; and again, without end
```

```powershell
PS> .\overflow.exe
PS> $LASTEXITCODE
-1073741571
```

The number is `0xC00000FD` in hex. It is the code of Windows for a full stack. Below the stack lies a page of memory that nobody may touch, the guard page. It works like the bumper at the end of a railway track. When a program runs into it, the processor calls the kernel, and the kernel ends the program. This is a stack overflow. In real programs it nearly always happens because a function calls itself again and again. You will see it in chapter 30.

---

## Part 3: The code of this lesson

**`WEEK034/digits.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

NUMBER                        equ 507                           ; number to show
BASE                          equ 10                            ; divide by this

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Turns a number into letters.
;
; @details Division finds the last digit first. The stack turns the order around.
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
  mov       ebx, NUMBER                                         ; load the number
  mov       r12d, BASE                                          ; load the divisor
  mov       r13d, 0                                             ; no digit is on the stack
.main_Split:
  mov       eax, ebx                                            ; load what is left
  xor       edx, edx                                            ; clear the upper half
  div       r12d                                                ; edx is the last digit
  mov       ebx, eax                                            ; keep the rest
  push      rdx                                                 ; put the digit on the stack
  inc       r13d                                                ; count it
  cmp       ebx, 0                                              ; is anything left?
  jne       .main_Split                                         ; yes, go on
.main_Show:
  pop       rcx                                                 ; take the last digit off
  add       ecx, '0'                                            ; turn it into a letter
  call      Put                                                 ; show it
  dec       r13d                                                ; one digit less
  jnz       .main_Show                                          ; repeat for all digits
.main_End:
  mov       ecx, 10                                             ; load the code for a new line
  call      Put                                                 ; end the line
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows

;
; @brief   Shows one letter.
;
; @details rsp may lie anywhere, so it is rounded down first. rbp keeps the old one.
;
; @param   ecx  the letter
; @retval  None
;
Put:
.Put_Push_Registers:
  push      rbp                                                 ; push rbp to the stack
  mov       rbp, rsp                                            ; remember where rsp is
  and       rsp, -16                                            ; round down to 16 bytes
  sub       rsp, 32                                             ; reserve space on the stack
.Put_Show:
  call      putchar                                             ; show the letter
.Put_Pop_Registers:
  mov       rsp, rbp                                            ; go back to the old place
  pop       rbp                                                 ; pop rbp from the stack
  ret                                                           ; return to caller
```

> **Not explained yet**
>
> - `call`: goes to a function (chapter 25)

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

The function `Put` shows one letter. `rsp` can lie anywhere when it is called, because the number of digits on the stack changes. But the library wants `rsp` to be a number that can be divided by 16. So `Put` keeps the old `rsp` in `rbp`, rounds it down with `and rsp, -16`, and puts the old one back at the end. You know this mask from chapter 21. The reason for the 16 comes in chapter 27.

> **Try it**
>
> 1. Change `NUMBER` to 90210 and to 0. Why does 0 work, although “nothing is left” from the start?
> 2. Change `BASE` to 2. What do you see now? Try 8, too.
> 3. Look at the stack with `gdb`: stop at `main`, do some `stepi` and then type `x/4xg $rsp`. The `g` stands for *giant*, 8 bytes.

---

## Part 4: Common mistakes

- **One `push` without its `pop`.** The program crashes at `ret`, far away from the mistake.
- **Popping in the wrong order.** `push rbx`, `push r12`, and then `pop rbx` first: both registers have changed their numbers.
- **A jump that skips the `pop`.** In every way through your code, the stack must end where it began.
- **Reading fresh room.** It holds old numbers, not zeros.

See every line of the programs of this chapter at work in [WEEK034a.md](WEEK034a.md).

---

## Part 5: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Where is rsp?

`rsp` is `0x5000` at the start of each row.

| **Instructions**           | **`rsp` after them** |
| -------------------------- | -------------------- |
| two times `push`           |                      |
| `push`, `push`, `pop`      |                      |
| `sub rsp, 32`              |                      |
| `push`, then `sub rsp, 24` |                      |
| `push`, `add rsp, 8`       |                      |

### 2. Put the lines in order

The program swaps `eax` and `ecx` without a third register. There are two right answers for the two `push`, if you change the `pop` with them. Find one.

```nasm
[  ]  push      rax
[  ]  pop       rcx
[  ]  mov       eax, 4
[  ]  pop       rax
[  ]  push      rcx
[  ]  mov       ecx, 9
```

### 3. Fill the gaps

8 must survive the calculation. The result is 6 × 7 + 8.

```nasm
mov       eax, 8                    ; load a number
_____      rax                      ; keep it safe
mov       eax, 6                    ; load another number
imul      eax, eax, 7               ; calculate with it
pop       _____                     ; get the first number back
add       eax, _____                ; add it
ret                                 ; return to Windows
```

### 4. Trace it

`rsp` is `0x3000` at the start. `[rsp]` is the number on top.

|     | **After this line** | **`rax`** | **`rcx`** | **`rsp`** | **`[rsp]`** |
| --- | ------------------- | --------- | --------- | --------- | ----------- |
| 1   | `mov eax, 5`        |           |           |           |             |
| 2   | `push rax`          |           |           |           |             |
| 3   | `push 7`            |           |           |           |             |
| 4   | `add [rsp], rax`    |           |           |           |             |
| 5   | `pop rcx`           |           |           |           |             |
| 6   | `pop rax`           |           |           |           |             |
| 7   | `add eax, ecx`      |           |           |           |             |

### 5. Be the repair shop

The program should give 7. It crashes. To which address does `ret` jump, and which line is missing?

**`WEEK034/broken.asm`**

```nasm
  mov       eax, 7                                              ; load a number
  push      rax                                                 ; keep it safe
  mov       ecx, 3                                              ; do something else
  add       ecx, eax                                            ; and something more
  ret                                                           ; return to Windows
```

### 6. Draw the stack

`rsp` is `0x4000`. Draw all places from `0x3FE0` to `0x4000` after these lines, and mark `rsp`. What is still in memory, although it is not on the stack any more?

```nasm
  push      1                                                   ; first number
  push      2                                                   ; second number
  push      3                                                   ; third number
  pop       rax                                                 ; take one off
  pop       rax                                                 ; take another one off
  push      9                                                   ; a new number
```

### 7. A calculator

You can write 5 + 3 also as `5 3 +`: first the numbers, then the sign. Then you never need brackets. (5 + 3) × 2 − 4 becomes `5 3 + 2 * 4 -`. A stack can calculate that. A number is pushed. A sign takes two numbers off, calculates, and pushes the result. Write `calculator.asm` for this row. Many real calculators and programming languages work this way inside.

### 8. For the game

A puzzle game needs an undo key. Before each move, push the place of the player. To undo a move, pop it. Write `undo.asm`: the player stands at 10 and moves by 5, by 20 and by −3. Then undo the last two moves. Don’t forget to clean the stack before `ret`.

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 6: Review

1. Which two steps does `push rax` do?
2. In which direction does the stack grow?
3. What does LIFO mean?
4. Why must registers be popped in the opposite order?
5. What lies in room that you have just taken with `sub rsp, 64`?
6. What is a guard page for?
7. *Chapter 23:* Which four parts does the loop `.main_Split` have? Name its end.
8. *Chapter 20:* Why is `edx` cleared before the `div`?
9. *Chapter 4:* What is `0x3000` minus 16?

---

## Part 7: The Programs of This Week

All programs of this chapter lie in the folder `WEEK034`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK034
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [calculator.asm](calculator.asm) | Solution: a calculator with a stack. *(solution of an exercise)* |
| [digits.asm](digits.asm) | Shows the digits of a number in the right order. |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [gaps.asm](gaps.asm) | Exercise: this program has gaps in the book. |
| [order.asm](order.asm) | Exercise: the lines of this program are mixed in the book. *(solution of an exercise)* |
| [overflow.asm](overflow.asm) | Fills the stack until it is full. It crashes on purpose. |
| [room.asm](room.asm) | Uses room on the stack without push. |
| [trace.asm](trace.asm) | Exercise: trace this program on paper. *(solution of an exercise)* |
| [undo.asm](undo.asm) | Solution: takes back the last two moves. *(solution of an exercise)* |
| [watch.asm](watch.asm) | Watches rsp while numbers come and go. |

Build a program and run it like this:

```powershell
PS> nasm -f win64 broken.asm
PS> gcc broken.obj -o broken.exe
PS> .\broken.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK034a.md](WEEK034a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [24-stack.pdf](../textbook/steps/24-stack.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. sub `rsp` makes room without writing.
2. Give back exactly as much as you took.
3. Old numbers stay below `rsp`, but nobody guards them.
4. When the stack is full, the program ends.

---

## Glossary

|                    |                                                              |
| ------------------ | ------------------------------------------------------------ |
| **stack pointer**  | The register `rsp`. It holds the address of the top of the stack. |
| **LIFO**           | Last in, first out.                                          |
| **guard page**     | Memory below the stack that nobody may touch.                |
| **stack overflow** | The stack is full, and the program is ended.                 |

---

## Additional Resources

- [Slides of this week](WEEK034-SLIDES.pdf)
- [Every step in GDB](WEEK034a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/24-stack.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 33](../WEEK033/WEEK033.md) | [All weeks](../README.md#syllabus) | [Week 35](../WEEK035/WEEK035.md)
