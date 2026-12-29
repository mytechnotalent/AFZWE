# Week 58: Sorting: Quicksort, the Race and Binary Search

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

- Sort a list in two very different ways
- Count the steps of a program and say how it grows
- Find a number among a million with twenty questions
- Choose the right way for a game

This week belongs to **Chapter 42: Sorting, searching and speed** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the second half of the chapter.

## Review from Week 57

Last week was about *Sorting: Insertion Sort and Counting Steps*. You should be able to explain these sentences in your own words:

- Insertion sort works like a hand of cards
- Twice as much data needs four times as many steps
- Count steps, not seconds
- For short lists the simple way is good

---

## Part 1: Splitting instead of moving

Now a completely different plan. Your class should stand in a row, sorted by size. One student is the judge. Everybody who is smaller goes to the left, all others go to the right. Then the judge steps between both groups, **and stands right already, for ever**. Each group does the same again with a judge of its own, until every group has only one member. This is quicksort.

**`WEEK058/quick.asm`**

```nasm
.Quick_Sort_Split:
  mov       eax, [rbx+r13*4]                                    ; the last number is the judge
  mov       r10d, r12d                                          ; the next small one goes here
  mov       r11d, r12d                                          ; begin with the first number
.Quick_Sort_Look:
  mov       r9d, [rbx+r11*4]                                    ; load one number
  cmp       r9d, eax                                            ; is it smaller than the judge?
  jge       .Quick_Sort_Skip                                    ; no, it may stay
  mov       r8d, [rbx+r10*4]                                    ; load the one in front
  mov       [rbx+r10*4], r9d                                    ; put the small one there
  mov       [rbx+r11*4], r8d                                    ; put the other one here
  inc       r10d                                                ; one small number more
.Quick_Sort_Skip:
  inc       r11d                                                ; go to the next number
  cmp       r11d, r13d                                          ; compare with the last index
  jl        .Quick_Sort_Look                                    ; repeat for all
  mov       r8d, [rbx+r10*4]                                    ; load the first large one
  mov       [rbx+r10*4], eax                                    ; the judge goes between both
  mov       [rbx+r13*4], r8d                                    ; the large one goes to the end
.Quick_Sort_Sides:
```

The judge is the last number. `r11d` walks through the list and looks at every number. `r10d` marks the place for the next small one. If a number is small, it changes places with the one at `r10d`. At the end the judge goes there. Follow it on paper for 50, 20, 80, 10, 60, 30. The judge is 30:

| **Number** | **Smaller than 30?** | **r10d after it** | **List after it**     |
| ---------- | -------------------- | ----------------- | --------------------- |
| 50         | no                   | 0                 | 50 20 80 10 60 30     |
| 20         | yes                  | 1                 | 20 50 80 10 60 30     |
| 80         | no                   | 1                 | 20 50 80 10 60 30     |
| 10         | yes                  | 2                 | 20 10 80 50 60 30     |
| 60         | no                   | 2                 | 20 10 80 50 60 30     |
| the judge  |                      | 2                 | 20 10 **30** 50 60 80 |

30 stands at its final place. On the left are 20 and 10, on the right 50, 60 and 80. And then the function calls itself twice:

**`WEEK058/quick.asm`**

```nasm
.Quick_Sort_Sides:
  mov       r14d, r10d                                          ; keep the place of the judge
  mov       rcx, rbx                                            ; load address of the list
  mov       edx, r12d                                           ; load the first index
  lea       r8d, [r14-1]                                        ; it ends before the judge
  call      Quick_Sort                                          ; sort the left side
  mov       rcx, rbx                                            ; load address of the list
  lea       edx, [r14+1]                                        ; it begins behind the judge
  mov       r8d, r13d                                           ; load the last index
  call      Quick_Sort                                          ; sort the right side
.Quick_Sort_Pop_Registers:
```

You know everything here from chapter 30. The smallest case is a part with one number, or none. The place of the judge must be in a non-volatile register, because we still need it after the first call.

**`WEEK058/quick.asm`**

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
; @brief   Sorts a part of a list.
;
; @details Small numbers go to the left, then both sides are sorted alone.
;
; @param   rcx  address of the list
; @param   edx  first index
; @param   r8d  last index
; @retval  None
;
Quick_Sort:
.Quick_Sort_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep address of the list
  mov       r12d, edx                                           ; keep the first index
  mov       r13d, r8d                                           ; keep the last index
  cmp       r12d, r13d                                          ; is there only one number?
  jge       .Quick_Sort_Pop_Registers                           ; yes, it is sorted
.Quick_Sort_Split:
  mov       eax, [rbx+r13*4]                                    ; the last number is the judge
  mov       r10d, r12d                                          ; the next small one goes here
  mov       r11d, r12d                                          ; begin with the first number
.Quick_Sort_Look:
  mov       r9d, [rbx+r11*4]                                    ; load one number
  cmp       r9d, eax                                            ; is it smaller than the judge?
  jge       .Quick_Sort_Skip                                    ; no, it may stay
  mov       r8d, [rbx+r10*4]                                    ; load the one in front
  mov       [rbx+r10*4], r9d                                    ; put the small one there
  mov       [rbx+r11*4], r8d                                    ; put the other one here
  inc       r10d                                                ; one small number more
.Quick_Sort_Skip:
  inc       r11d                                                ; go to the next number
  cmp       r11d, r13d                                          ; compare with the last index
  jl        .Quick_Sort_Look                                    ; repeat for all
  mov       r8d, [rbx+r10*4]                                    ; load the first large one
  mov       [rbx+r10*4], eax                                    ; the judge goes between both
  mov       [rbx+r13*4], r8d                                    ; the large one goes to the end
.Quick_Sort_Sides:
  mov       r14d, r10d                                          ; keep the place of the judge
  mov       rcx, rbx                                            ; load address of the list
  mov       edx, r12d                                           ; load the first index
  lea       r8d, [r14-1]                                        ; it ends before the judge
  call      Quick_Sort                                          ; sort the left side
  mov       rcx, rbx                                            ; load address of the list
  lea       edx, [r14+1]                                        ; it begins behind the judge
  mov       r8d, r13d                                           ; load the last index
  call      Quick_Sort                                          ; sort the right side
.Quick_Sort_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Sorts six numbers.
;
; @details The function calls itself for both sides.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Numbers]                                      ; load address of the list
  mov       edx, 6                                              ; load the count
  call      Show_List                                           ; show it
  lea       rcx, [Numbers]                                      ; load address of the list
  mov       edx, 0                                              ; first index
  mov       r8d, 5                                              ; last index
  call      Quick_Sort                                          ; sort everything
  lea       rcx, [Numbers]                                      ; load address of the list
  mov       edx, 6                                              ; load the count
  call      Show_List                                           ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 quick.asm
PS> gcc quick.obj -o quick.exe
PS> .\quick.exe
50 20 80 10 60 30 
10 20 30 50 60 80 
```

---

## Part 2: The race

Both programs sort exactly the same numbers. How many comparisons do they need?

**`WEEK058/race.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Counts:
  dd        100, 1000, 10000                                    ; three sizes
Text:
  db        "%5d numbers: insertion %8d, quick %6d", 10, 0      ; line
Compared:
  dd        0                                                   ; how many comparisons were made

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Numbers:
  resd      10000                                               ; room for the largest list

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Fills the list with numbers that look like chance.
;
; @details The seed is always 1, so the numbers are always the same.
;
; @param   ecx  how many
; @retval  None
;
Fill:
.Fill_Start:
  mov       eax, 1                                              ; begin with the seed 1
  lea       r10, [Numbers]                                      ; load address of the list
  xor       r11d, r11d                                          ; begin with number 0
.Fill_Next:
  imul      eax, eax, 1103515245                                ; mix the bits
  add       eax, 12345                                          ; and move them
  mov       edx, eax                                            ; copy the number
  shr       edx, 16                                             ; take the upper bits
  mov       [r10+r11*4], edx                                    ; store them
  inc       r11d                                                ; go to the next one
  cmp       r11d, ecx                                           ; compare with the count
  jl        .Fill_Next                                          ; repeat for all
  ret                                                           ; return to caller

;
; @brief   Sorts like a hand of cards.
;
; @details Every comparison of two numbers is counted.
;
; @param   rcx  address of the list
; @param   edx  how many
; @retval  None
;
Insertion_Sort:
.Insertion_Sort_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, 1                                              ; begin with the second number
.Insertion_Sort_Next:
  mov       r10d, ebx                                           ; begin at its own place
  mov       eax, [rcx+r10*4]                                    ; take the number out
.Insertion_Sort_Look:
  cmp       r10d, 0                                             ; is this the front?
  je        .Insertion_Sort_Store                               ; yes, put it here
  inc       dword [Compared]                                    ; count the comparison
  mov       r11d, [rcx+r10*4-4]                                 ; load the one before
  cmp       r11d, eax                                           ; is it larger?
  jle       .Insertion_Sort_Store                               ; no, put the number here
  mov       [rcx+r10*4], r11d                                   ; move it one place back
  dec       r10d                                                ; go one place forward
  jmp       .Insertion_Sort_Look                                ; look again
.Insertion_Sort_Store:
  mov       [rcx+r10*4], eax                                    ; put the number down
  inc       ebx                                                 ; go to the next number
  cmp       ebx, edx                                            ; compare with the count
  jl        .Insertion_Sort_Next                                ; repeat for all
.Insertion_Sort_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Sorts a part of a list.
;
; @details Small numbers go to the left, then both sides are sorted alone.
;
; @param   rcx  address of the list
; @param   edx  first index
; @param   r8d  last index
; @retval  None
;
Quick_Sort:
.Quick_Sort_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep address of the list
  mov       r12d, edx                                           ; keep the first index
  mov       r13d, r8d                                           ; keep the last index
  cmp       r12d, r13d                                          ; is there only one number?
  jge       .Quick_Sort_Pop_Registers                           ; yes, it is sorted
.Quick_Sort_Split:
  mov       eax, [rbx+r13*4]                                    ; the last number is the judge
  mov       r10d, r12d                                          ; the next small one goes here
  mov       r11d, r12d                                          ; begin with the first number
.Quick_Sort_Look:
  inc       dword [Compared]                                    ; count the comparison
  mov       r9d, [rbx+r11*4]                                    ; load one number
  cmp       r9d, eax                                            ; is it smaller than the judge?
  jge       .Quick_Sort_Skip                                    ; no, it may stay
  mov       r8d, [rbx+r10*4]                                    ; load the one in front
  mov       [rbx+r10*4], r9d                                    ; put the small one there
  mov       [rbx+r11*4], r8d                                    ; put the other one here
  inc       r10d                                                ; one small number more
.Quick_Sort_Skip:
  inc       r11d                                                ; go to the next number
  cmp       r11d, r13d                                          ; compare with the last index
  jl        .Quick_Sort_Look                                    ; repeat for all
  mov       r8d, [rbx+r10*4]                                    ; load the first large one
  mov       [rbx+r10*4], eax                                    ; the judge goes between both
  mov       [rbx+r13*4], r8d                                    ; the large one goes to the end
.Quick_Sort_Sides:
  mov       r14d, r10d                                          ; keep the place of the judge
  mov       rcx, rbx                                            ; load address of the list
  mov       edx, r12d                                           ; load the first index
  lea       r8d, [r14-1]                                        ; it ends before the judge
  call      Quick_Sort                                          ; sort the left side
  mov       rcx, rbx                                            ; load address of the list
  lea       edx, [r14+1]                                        ; it begins behind the judge
  mov       r8d, r13d                                           ; load the last index
  call      Quick_Sort                                          ; sort the right side
.Quick_Sort_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Sorts lists with three sizes in both ways.
;
; @details Both ways get exactly the same numbers.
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
  xor       r12d, r12d                                          ; begin with size 0
.main_Next:
  lea       rax, [Counts]                                       ; load address of the sizes
  mov       ebx, [rax+r12*4]                                    ; load one size
  mov       ecx, ebx                                            ; load it as the parameter
  call      Fill                                                ; make the numbers
  mov       dword [Compared], 0                                 ; begin to count
  lea       rcx, [Numbers]                                      ; load address of the list
  mov       edx, ebx                                            ; load the count
  call      Insertion_Sort                                      ; sort slowly
  mov       r13d, [Compared]                                    ; keep the count
  mov       ecx, ebx                                            ; load the size
  call      Fill                                                ; make the same numbers again
  mov       dword [Compared], 0                                 ; begin to count
  lea       rcx, [Numbers]                                      ; load address of the list
  mov       edx, 0                                              ; first index
  lea       r8d, [rbx-1]                                        ; last index
  call      Quick_Sort                                          ; sort fast
  mov       edx, ebx                                            ; load the size
  mov       r8d, r13d                                           ; load the first count
  mov       r9d, [Compared]                                     ; load the second count
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
  inc       r12d                                                ; go to the next size
  cmp       r12d, 3                                             ; compare with the count
  jl        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 race.asm
PS> gcc race.obj -o race.exe
PS> .\race.exe
  100 numbers: insertion     2622, quick    607
 1000 numbers: insertion   250800, quick  11877
10000 numbers: insertion 25042792, quick 152142
```

For 100 numbers the difference is small. For 10,000 numbers insertion sort needs 25 million comparisons, and quicksort needs 152,142. That is more than 160 times less. If you look down the first column, you see the hundred times that we expected: 250,800 becomes 25,042,792.

Why is quicksort so good? Every round looks at all n numbers once. But each round halves the groups, more or less. So there are only about logn rounds.

But it has a weak point. If the list is sorted already, the last number is the largest one, and **all** others go to the left. Nothing is halved. Then quicksort is as slow as the other one, and it calls itself so often that the stack can overflow. Good programs take a judge from the middle, or three numbers and the middle one of them.

> **Look deeper**
>
> Where do the numbers for the race come from? `Fill` multiplies a number by 1,103,515,245, adds 12,345, and does this again and again. Only 32 bits are kept. The upper bits look like pure chance, but the row is always the same. That is good for tests. A game takes the clock as the first number, so each game is different.

---

## Part 3: The best plan depends on the data

Is insertion sort useless then? No! If a list is **nearly** sorted, each number moves only one or two places. Then it needs little more than n comparisons, and it beats quicksort.

In a 3D game the enemies are sorted by distance in every picture. From one picture to the next nearly nothing changes. So the simple way is the best one here. Always ask: how much data, and what does it look like?

---

## Part 4: Searching in a sorted list

Why do we sort at all? Because searching becomes easy. You had this idea in your guessing game in chapter 31: **always ask for the middle.**

**`WEEK058/search.asm`**

```nasm
.Search_Look:
  mov       eax, -1                                             ; expect that it is not there
  cmp       r10d, r11d                                          ; is anything left?
  jg        .Search_Done                                        ; no, stop
  lea       eax, [r10+r11]                                      ; add both ends
  shr       eax, 1                                              ; the half is the middle
  cmp       [rcx+rax*4], edx                                    ; compare with the middle
  je        .Search_Done                                        ; found
  jl        .Search_Right                                       ; the middle is too small
  lea       r11d, [rax-1]                                       ; go on in the left half
  jmp       .Search_Look                                        ; look again
.Search_Right:
  lea       r10d, [rax+1]                                       ; go on in the right half
  jmp       .Search_Look                                        ; look again
.Search_Done:
```

`r10d` and `r11d` are the lowest and the highest index that are still possible. Each question throws away half of what is left. If the lower one gets higher than the upper one, nothing is left, and the number isn’t there.

**`WEEK058/search.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Numbers:
  dd        10, 20, 30, 50, 60, 80                              ; must be sorted
Text:
  db        "%d: index %d", 10, 0                               ; line for one search

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Searches a number in a sorted list.
;
; @details It always asks for the middle. Half of the list falls away.
;
; @param   rcx  address of the list
; @param   edx  the number
; @param   r8d  how many
; @retval  eax  index of the number, or -1
;
Search:
.Search_Start:
  xor       r10d, r10d                                          ; lowest index that is possible
  lea       r11d, [r8-1]                                        ; highest index that is possible
.Search_Look:
  mov       eax, -1                                             ; expect that it is not there
  cmp       r10d, r11d                                          ; is anything left?
  jg        .Search_Done                                        ; no, stop
  lea       eax, [r10+r11]                                      ; add both ends
  shr       eax, 1                                              ; the half is the middle
  cmp       [rcx+rax*4], edx                                    ; compare with the middle
  je        .Search_Done                                        ; found
  jl        .Search_Right                                       ; the middle is too small
  lea       r11d, [rax-1]                                       ; go on in the left half
  jmp       .Search_Look                                        ; look again
.Search_Right:
  lea       r10d, [rax+1]                                       ; go on in the right half
  jmp       .Search_Look                                        ; look again
.Search_Done:
  ret                                                           ; return to caller

;
; @brief   Searches 60 and 40.
;
; @details -1 means that the number is not in the list.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Numbers]                                      ; load address of the list
  mov       edx, 60                                             ; load the number
  mov       r8d, 6                                              ; load the count
  call      Search                                              ; search it
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, 60                                             ; load the number
  mov       r8d, eax                                            ; load the index
  call      printf                                              ; show it
  lea       rcx, [Numbers]                                      ; load address of the list
  mov       edx, 40                                             ; load the number
  mov       r8d, 6                                              ; load the count
  call      Search                                              ; search it
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, 40                                             ; load the number
  mov       r8d, eax                                            ; load the index
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 search.asm
PS> gcc search.obj -o search.exe
PS> .\search.exe
60: index 4
40: index -1
```

For 1,000,000 numbers at most 20 questions are needed. If you look at every number instead, it is half a million on average. One sort and then thousands of fast searches: that is a good trade.

> **Watch out**
>
> Binary search needs a **sorted** list. If the list isn’t sorted, the program doesn’t crash. It just says “not there” about numbers that are there. Such mistakes are hard to find.

---

## Part 5: The code of this lesson

**`WEEK058/insertion.asm`**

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

> **Try it**
>
> 1. Sort from the highest to the lowest number. Which one instruction must change?
> 2. Give `insertion` a list that is sorted already. What do you see?
> 3. Search for 10, for 80 and for 90 with `search`. Count the rounds with the debugger.

---

## Part 6: Common mistakes

- **The loop reads one element too many.** If you compare each number with its neighbor, a list with 6 numbers has only 5 pairs.
- **Signed or unsigned?** `jl` and `jg` for numbers that may be below zero, `jb` and `ja` for addresses.
- **The judge is sorted again.** Then a group never gets smaller, and the recursion never ends.
- **A swap with only one register.** The first number is overwritten before it was saved.

See every line of the programs of this chapter at work in [WEEK058a.md](WEEK058a.md).

---

## Part 7: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Sort on paper

Sort 7, 3, 9, 1, 5 like a hand of cards. Write the list after each round. How many comparisons did you need?

### 2. Be the judge

Do the first round of quicksort for 8, 2, 6, 9, 1, 5. The judge is the 5. Where does it stand at the end, and what is on its left?

### 3. Put the lines in order

The program puts two numbers in the right order.

```nasm
[  ]  cmp       eax, ecx
[  ]  mov       [rbx], ecx
[  ]  lea       rbx, [Pair]
[  ]  jle       .main_Show
[  ]  mov       ecx, [rbx+4]
[  ]  mov       [rbx+4], eax
[  ]  mov       eax, [rbx]
```

### 4. Search by hand

The list is 10, 20, 30, 50, 60, 80. You search for 20. Fill the table.

| **lowest**       | **highest**      | **middle**       | **what happens** |
| ---------------- | ---------------- | ---------------- | ---------------- |
| 0                | 5                | 2                | 30 is too large  |
| 0                | \_\_\_\_\_\_\_\_ | \_\_\_\_\_\_\_\_ | \_\_\_\_\_\_\_\_ |
| \_\_\_\_\_\_\_\_ | \_\_\_\_\_\_\_\_ | \_\_\_\_\_\_\_\_ | \_\_\_\_\_\_\_\_ |

### 5. Be the repair shop

A third way to sort: walk through the list and swap neighbors that stand wrong. Repeat until everything is right. This one is called *bubble sort*. But the program shows `20 50 80 10` and should show `10 20 50 80`. Only one instruction is wrong.

**`WEEK058/broken.asm`**

```nasm
.main_Next:
  mov       eax, [rbx+rdx*4]                                    ; load one number
  mov       r8d, [rbx+rdx*4+4]                                  ; load its neighbor
  cmp       eax, r8d                                            ; compare both
  jge       .main_Skip                                          ; branch if the order is right
  mov       [rbx+rdx*4], r8d                                    ; swap them
  mov       [rbx+rdx*4+4], eax                                  ; second half of the swap
.main_Skip:
```

### 6. How does it grow?

A program needs 1 second for 1,000 things. How long does it need for 10,000 things, if it grows like O(n)? And like O(n<sup>2</sup>)? And for 1,000,000 things in both cases? Give the last answer in days.

### 7. Two rows become one

Two lists are sorted already. Make one sorted list out of them in `merge.asm`. Hint: only the two numbers at the front can be the next one. Put a very large number at the end of each list, so you don’t need a special case.

### 8. Sorting without comparing

Here are eight dice throws: 3, 6, 1, 3, 2, 6, 3, 5. Sort them in `counting.asm` **without a single comparison of two throws**. Hint: there are only six different numbers.

### 9. For the game

Things in a 3D room are drawn from the farthest to the nearest, so the near ones cover the far ones. Take four things with a name and a distance: wall 40, barrel 15, imp 70, key 25. Write `far.asm`, sort them and show them in the order in which they must be drawn. The whole struct has to move, not only the distance.

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 8: Review

1. What is an algorithm?
2. What does O(n<sup>2</sup>) mean if the data gets ten times larger?
3. How often can you halve 1,024 until 1 is left?
4. What does the judge do in quicksort?
5. When is insertion sort better than quicksort?
6. What must be true before you may use binary search?
7. *Chapter 30:* What is the smallest case of `Quick_Sort`?
8. *Chapter 27:* Why is the place of the judge kept in `r14d`?
9. *Chapter 41:* Why is a tree fast at searching?

---

## Part 9: The Programs of This Week

All programs of this chapter lie in the folder `WEEK058`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK058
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

Go to [WEEK058a.md](WEEK058a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [42-sorting.pdf](../textbook/steps/42-sorting.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. Quicksort splits the list at one element.
2. A bad split makes it slow.
3. The best plan depends on the data.
4. Binary search halves the list with every question, but it must be sorted.

---

## Glossary

|                    |                                                             |
| ------------------ | ----------------------------------------------------------- |
| **algorithm**      | A plan that solves a problem step by step.                  |
| **big O**          | A short way to say how the work grows with the data.        |
| **insertion sort** | Puts one element after the other at its place.              |
| **quicksort**      | Splits the list into small and large ones, again and again. |
| **logarithm**      | How often you can halve a number until 1 is left.           |

---

## Additional Resources

- [Slides of this week](WEEK058-SLIDES.pdf)
- [Every step in GDB](WEEK058a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/42-sorting.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 57](../WEEK057/WEEK057.md) | [All weeks](../README.md#syllabus) | [Week 59](../WEEK059/WEEK059.md)
