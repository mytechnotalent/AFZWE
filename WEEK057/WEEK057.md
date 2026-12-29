# Week 57: Sorting: Insertion Sort and Counting Steps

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

- Sort a list in two very different ways
- Count the steps of a program and say how it grows
- Find a number among a million with twenty questions
- Choose the right way for a game

This week belongs to **Chapter 42: Sorting, searching and speed** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the first half of the chapter.

## Review from Week 56

Last week was about *Trees and Hash Tables: Finding Things Quickly*. You should be able to explain these sentences in your own words:

- In a tree, smaller is left and larger is right
- A tree that is well mixed needs few steps
- A hash turns a word into a place
- Two words can get the same place, so plan for it

---

Two programs do exactly the same job, on the same computer. One needs a second, the other one twenty minutes. The slow one isn’t badly written. It has a bad **plan**. A plan for solving a problem step by step is called an algorithm. This chapter is about choosing good ones, and sorting is the best place to learn it.

---

## Part 1: Sorting like a hand of cards

How do you sort cards in your hand? You take one card after the other and put it at its place among the cards that are sorted already. This is called *insertion sort*:

![Figure](img/WEEK057-FIG01.svg)

*Green is sorted, red is the card that comes next.*

The function `Put_In` does this for one card. It takes the number out of the list, so there is a free place. Then larger numbers move one place back, until the right place is free:

**`WEEK057/insertion.asm`**

```nasm
.Put_In_Look:
  cmp       r10d, 0                                             ; is this the front?
  je        .Put_In_Store                                       ; yes, put it here
  mov       r11d, [rcx+r10*4-4]                                 ; load the one before
  cmp       r11d, eax                                           ; is it larger?
  jle       .Put_In_Store                                       ; no, put the number here
  mov       [rcx+r10*4], r11d                                   ; move it one place back
  dec       r10d                                                ; go one place forward
  jmp       .Put_In_Look                                        ; look again
.Put_In_Store:
  mov       [rcx+r10*4], eax                                    ; put the number down
  ret                                                           ; return to caller
```

`main` calls it for every card, beginning with the second one, because one card alone is always sorted.

> **Stop and predict**
>
> The list is 50, 20, 80, 10, 60, 30. How does it look after each of the five rounds? Write down all five lines before you go on.

**`WEEK057/insertion.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Form:
  db        "%d ", 0                                            ; one number
Numbers:
  dd        50, 20, 80, 10, 60, 30                              ; six numbers

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows all numbers of a list in one line.
;
; @details It ends the line, too.
;
; @param   rcx  address of the list
; @param   edx  how many numbers
; @retval  None
;
Show_List:
.Show_List_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the address
  mov       r12d, edx                                           ; keep the count
  mov       r13d, 0                                             ; begin with number 0
.Show_List_Next:
  lea       rcx, [Form]                                         ; load address of the line
  mov       edx, [rbx+r13*4]                                    ; load one number
  call      printf                                              ; show it
  inc       r13d                                                ; go to the next one
  cmp       r13d, r12d                                          ; compare with the count
  jl        .Show_List_Next                                     ; repeat for all
  mov       ecx, 10                                             ; load the letter
  call      putchar                                             ; end the line
.Show_List_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Puts one number at its place among the numbers before it.
;
; @details Larger numbers move one place back.
;
; @param   rcx  address of the list
; @param   edx  index of the number
; @retval  None
;
Put_In:
.Put_In_Start:
  mov       r10d, edx                                           ; begin at its own place
  mov       eax, [rcx+r10*4]                                    ; take the number out
.Put_In_Look:
  cmp       r10d, 0                                             ; is this the front?
  je        .Put_In_Store                                       ; yes, put it here
  mov       r11d, [rcx+r10*4-4]                                 ; load the one before
  cmp       r11d, eax                                           ; is it larger?
  jle       .Put_In_Store                                       ; no, put the number here
  mov       [rcx+r10*4], r11d                                   ; move it one place back
  dec       r10d                                                ; go one place forward
  jmp       .Put_In_Look                                        ; look again
.Put_In_Store:
  mov       [rcx+r10*4], eax                                    ; put the number down
  ret                                                           ; return to caller

;
; @brief   Sorts six numbers and shows every round.
;
; @details In front of number r14d everything is sorted already.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      r14                                                 ; push r14 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       r14d, 1                                             ; one card alone is always sorted
.main_Next:
  lea       rcx, [Numbers]                                      ; load address of the list
  mov       edx, r14d                                           ; load the number of the card
  call      Put_In                                              ; put it at its place
  lea       rcx, [Numbers]                                      ; load address of the list
  mov       edx, 6                                              ; load the count
  call      Show_List                                           ; show it
  inc       r14d                                                ; go to the next card
  cmp       r14d, 6                                             ; compare with the count
  jl        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r14                                                 ; pop r14 from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 insertion.asm
PS> gcc insertion.obj -o insertion.exe
PS> .\insertion.exe
20 50 80 10 60 30 
20 50 80 10 60 30 
10 20 50 80 60 30 
10 20 50 60 80 30 
10 20 30 50 60 80 
```

The second round changes nothing, because 80 stands right already. In the third round the 10 must go past three numbers.

---

## Part 2: Counting steps

How long does that take? Seconds are a bad answer, because every computer is different. We count **how often two numbers are compared**.

Take the worst case, a list in the wrong order. Card number 1 is compared with 1 other, card 2 with 2, and the last one with all others. For six cards these are 1 + 2 + 3 + 4 + 5 = 15 comparisons. There is a famous trick for such sums. Write the row twice, once forward and once backward:

|       |       |       |       |       |          |
| ----- | ----- | ----- | ----- | ----- | -------- |
| 1     | 2     | 3     | 4     | 5     | = 15     |
| 5     | 4     | 3     | 2     | 1     | = 15     |
| **6** | **6** | **6** | **6** | **6** | **= 30** |

Five times 6 is 30, and half of it is 15. For n cards that is n × (n − 1) / 2. The numbers grow fast:

| **Cards** | **Worst case**  | **In words**    |
| --------- | --------------- | --------------- |
| 10        | 45              | nothing         |
| 100       | 4,950           | still nothing   |
| 1,000     | 499,500         | half a million  |
| 10,000    | 49,995,000      | fifty million   |
| 1,000,000 | 499,999,500,000 | half a trillion |

**Ten times more cards make a hundred times more work.** This is the important sentence. The exact number doesn’t matter so much. What counts is the way it grows. Programmers write it like this: O(n<sup>2</sup>). Read it as “it grows like n squared”, or “big O of n squared”. Small things, such as the half or the minus 1, are left out on purpose.

| **Written**      | **Ten times more data means** | **Example**                    |
| ---------------- | ----------------------------- | ------------------------------ |
| O(1)             | the same work                 | load element 5,000 of an array |
| O(logn)          | a few steps more              | binary search                  |
| O(n)             | ten times more work           | find the highest number        |
| O(nlogn)         | a little more than ten times  | quicksort, in the next section |
| O(n<sup>2</sup>) | a hundred times more          | insertion sort                 |

And what is logn? It is an answer to a simple question: **how often can I halve n until only 1 is left?** 8 becomes 4, 2, 1. So log8 is 3. For 1,000 it is about 10, and for a million about 20. It is the number of bits from chapter 3 again. (In mathematics this one is written log<sub>2</sub>. In big O nobody writes the 2.)

---

## Part 3: The Programs of This Week

All programs of this chapter lie in the folder `WEEK057`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK057
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [counting.asm](counting.asm) | Solution: sorts dice throws without a comparison. *(solution of an exercise)* |
| [far.asm](far.asm) | Solution: draws the farthest thing first. *(solution of an exercise)* |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [insertion.asm](insertion.asm) | Sorts like a hand of cards. |
| [merge.asm](merge.asm) | Solution: makes one sorted list out of two. *(solution of an exercise)* |
| [order.asm](order.asm) | Exercise: the lines of this program are mixed in the book. *(solution of an exercise)* |
| [quick.asm](quick.asm) | Sorts by splitting the list again and again. |
| [race.asm](race.asm) | Counts the comparisons of two ways to sort. |
| [search.asm](search.asm) | Finds a number in a sorted list. |

Build a program and run it like this:

```powershell
PS> nasm -f win64 broken.asm
PS> gcc broken.obj -o broken.exe
PS> .\broken.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK057a.md](WEEK057a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [42-sorting.pdf](../textbook/steps/42-sorting.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. Insertion sort works like a hand of cards.
2. Twice as much data needs four times as many steps.
3. Count steps, not seconds.
4. For short lists the simple way is good.

---

## Additional Resources

- [Slides of this week](WEEK057-SLIDES.pdf)
- [Every step in GDB](WEEK057a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/42-sorting.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 56](../WEEK056/WEEK056.md) | [All weeks](../README.md#syllabus) | [Week 58](../WEEK058/WEEK058.md)
