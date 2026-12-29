# Week 47: Arrays: One Name for a Thousand Numbers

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

- Store many numbers in one list, and find each one with a calculation
- Choose the right step for bytes, words, dwords and qwords
- Walk through a list, search in it and insert something
- Put a map with rows and columns into memory

This week belongs to **Chapter 34: Lists of numbers** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 46

Last week was about *Project: A Text Adventure, the Engine and the Loop of Every Game*. You should be able to explain these sentences in your own words:

- The engine reads the table and knows no room by name
- A larger world needs no new code
- Every game repeats: ask, change, show
- This idea carries the whole 3D engine later

---

Welcome to Part 4. Your programs can decide and repeat now. But their data was small: one number for the health, one for the score. A real game has 200 enemies, 5,000 walls and a picture with two million points. You can’t give each of them a name. You need order, and order in memory means: *things of the same kind, one directly after the other.*

Such a list is called an array.

---

## Part 1: The address is a calculation

Think of a street in which every house is 4 meters wide. The first house begins at meter 0. Where does house number 3 begin? You don’t have to walk there and count. You calculate: 3 × 4 = meter 12.

![Figure](img/WEEK047-FIG01.svg)

*Five dwords in memory. Number 3 begins 12 bytes behind the start.*

So the rule for every array is:

address = start + number × size of one element

The number is called the index, and one thing in the list is an element. The index says *how many elements lie before this one*. That is why the first element has the index 0: nothing lies before it. It isn’t a strange habit of programmers. It is the distance.

The processor can do this calculation inside one instruction. You know the brackets from chapter 20:

**`WEEK047/list.asm`**

```nasm
.main_Next:
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the number
  lea       r8d, [rbx*4]                                        ; load the distance in bytes
  mov       r9d, [r12+rbx*4]                                    ; load the score
  call      printf                                              ; show it
  inc       ebx                                                 ; go to the next one
  cmp       ebx, COUNT                                          ; compare with the count
  jl        .main_Next                                          ; repeat for all
```

**`WEEK047/list.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Scores:
  dd        70, 20, 90, 40, 60                                  ; five scores
Scores_End:
Text:
  db        "number %d  distance %2d  score %d", 10, 0          ; line for one score

COUNT                         equ (Scores_End-Scores)/4         ; how many scores there are

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Walks through the list with a number that counts.
;
; @details ebx is the number of the score, r12 is the address of the list.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       r12, [Scores]                                       ; load address of the list
  mov       ebx, 0                                              ; begin with number 0
.main_Next:
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the number
  lea       r8d, [rbx*4]                                        ; load the distance in bytes
  mov       r9d, [r12+rbx*4]                                    ; load the score
  call      printf                                              ; show it
  inc       ebx                                                 ; go to the next one
  cmp       ebx, COUNT                                          ; compare with the count
  jl        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 list.asm
PS> gcc list.obj -o list.exe
PS> .\list.exe
number 0  distance  0  score 70
number 1  distance  4  score 20
number 2  distance  8  score 90
number 3  distance 12  score 40
number 4  distance 16  score 60
```

`r12` holds the start. `rbx` is the index, and `*4` is the size of a dword. Three facts, one address. And look at the count: NASM calculates it from two labels. If you add a sixth score, the program works with six, and you change nothing else.

---

## Part 2: The right step

Behind the star only 1, 2, 4 and 8 are allowed. These are exactly the sizes of a byte, a word, a dword and a qword. The processor makes the multiplication by moving bits, so it costs almost nothing.

**`WEEK047/sizes.asm`**

```nasm
.main_Small:
  lea       r12, [Bytes]                                        ; load address of the bytes
  movzx     edx, byte [r12+rbx]                                 ; 3 times 1 byte further
  lea       r12, [Words]                                        ; load address of the words
  movzx     r8d, word [r12+rbx*2]                               ; 3 times 2 bytes further
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Large:
  lea       r12, [Dwords]                                       ; load address of the dwords
  mov       edx, [r12+rbx*4]                                    ; 3 times 4 bytes further
  lea       r12, [Qwords]                                       ; load address of the qwords
  mov       r8, [r12+rbx*8]                                     ; 3 times 8 bytes further
```

**`WEEK047/sizes.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Bytes:
  db        10, 11, 12, 13                                      ; 1 byte for each number
Words:
  dw        20, 21, 22, 23                                      ; 2 bytes for each number
Dwords:
  dd        30, 31, 32, 33                                      ; 4 bytes for each number
Qwords:
  dq        40, 41, 42, 43                                      ; 8 bytes for each number
Text:
  db        "%d %d", 10, 0                                      ; line for two numbers

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows the last number of each list.
;
; @details The factor behind the star is the size of one number.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ebx, 3                                              ; always number 3
.main_Small:
  lea       r12, [Bytes]                                        ; load address of the bytes
  movzx     edx, byte [r12+rbx]                                 ; 3 times 1 byte further
  lea       r12, [Words]                                        ; load address of the words
  movzx     r8d, word [r12+rbx*2]                               ; 3 times 2 bytes further
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Large:
  lea       r12, [Dwords]                                       ; load address of the dwords
  mov       edx, [r12+rbx*4]                                    ; 3 times 4 bytes further
  lea       r12, [Qwords]                                       ; load address of the qwords
  mov       r8, [r12+rbx*8]                                     ; 3 times 8 bytes further
  lea       rcx, [Text]                                         ; load address of the line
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
PS> nasm -f win64 sizes.asm
PS> gcc sizes.obj -o sizes.exe
PS> .\sizes.exe
13 23
33 43
```

For all other sizes, for example 16 or 24 bytes, you multiply yourself with `imul`, or you move an address on step by step. You will see both in chapter 36.

> **Stop and predict**
>
> What do you get if you write `[r12+rbx]` for a list of dwords, with `rbx` = 1? Draw the bytes of the first two numbers, 70 and 20, on paper.
>
> My answer: \_\_\_\_\_\_\_\_

The bytes are `46 00 00 00 14 00 00 00`. From place 1 you read `00 00 00 14`. That is `0x14000000`, or 335,544,320. No crash and no message, only a crazy number. If you ever see a gigantic number that ends with many zeros in hex, think of a wrong step.

---

## Part 3: Walking through a list

Most work with arrays has the same form: a start, a question for each element, a step. Here is a function that finds the highest number:

**`WEEK047/highest.asm`**

```nasm
Highest:
.Highest_Start:
  mov       eax, [rcx]                                          ; begin with the first number
  xor       r10d, r10d                                          ; begin at number 0
.Highest_Next:
  cmp       [rcx+r10*4], eax                                    ; compare with the highest so far
  jle       .Highest_Skip                                       ; branch if it is not higher
  mov       eax, [rcx+r10*4]                                    ; keep it
.Highest_Skip:
  inc       r10d                                                ; go to the next number
  cmp       r10d, edx                                           ; compare with the count
  jl        .Highest_Next                                       ; repeat for all
  ret                                                           ; return to caller
```

It begins with the **first element**, not with 0. In chapter 32 you saw why. And the function gets two things, an address and a count. An address alone doesn’t tell you where the list ends. **An array in assembler is only a place and an agreement.** Nobody watches the end.

> **Watch out**
>
> Index 5 in a list of five elements is the sixth element, and it doesn’t exist. Reading there gives you the data that lies behind. Writing there destroys it. High-level languages check every index, and that costs time. You must check it yourself, at every place where the index comes from outside.

---

## Part 4: Making room in the middle

A list of high scores is sorted. Where does a new score go, and what happens to the others? There is no way to push memory apart. You have to **move** every element behind the new place, one by one, beginning at the end:

![Figure](img/WEEK047-FIG02.svg)

*65 comes between 70 and 60.*

**`WEEK047/insert.asm`**

```nasm
Insert:
.Insert_Start:
  mov       r10d, COUNT-1                                       ; begin with the last place
  cmp       edx, [rcx+r10*4]                                    ; is it better than the last one?
  jle       .Insert_Done                                        ; no, it does not get into the list
.Insert_Next:
  cmp       r10d, 0                                             ; is this the first place?
  je        .Insert_Store                                       ; yes, nothing is before it
  mov       eax, [rcx+r10*4-4]                                  ; load the score before this place
  cmp       eax, edx                                            ; compare it with the new one
  jge       .Insert_Store                                       ; it may stay, stop here
  mov       [rcx+r10*4], eax                                    ; move it one place back
  dec       r10d                                                ; go one place forward
  jmp       .Insert_Next                                        ; look at the next one
.Insert_Store:
  mov       [rcx+r10*4], edx                                    ; put the new score here
.Insert_Done:
  ret                                                           ; return to caller
```

**`WEEK047/insert.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

COUNT                         equ 5                             ; how many scores there are

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Form:
  db        "%d ", 0                                            ; one number
Scores:
  dd        90, 70, 60, 40, 20                                  ; five scores, highest first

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
; @brief   Puts a score at its place and moves the smaller ones.
;
; @details It begins at the end. The lowest score falls out of the list.
;
; @param   rcx  address of the list
; @param   edx  the new score
; @retval  None
;
Insert:
.Insert_Start:
  mov       r10d, COUNT-1                                       ; begin with the last place
  cmp       edx, [rcx+r10*4]                                    ; is it better than the last one?
  jle       .Insert_Done                                        ; no, it does not get into the list
.Insert_Next:
  cmp       r10d, 0                                             ; is this the first place?
  je        .Insert_Store                                       ; yes, nothing is before it
  mov       eax, [rcx+r10*4-4]                                  ; load the score before this place
  cmp       eax, edx                                            ; compare it with the new one
  jge       .Insert_Store                                       ; it may stay, stop here
  mov       [rcx+r10*4], eax                                    ; move it one place back
  dec       r10d                                                ; go one place forward
  jmp       .Insert_Next                                        ; look at the next one
.Insert_Store:
  mov       [rcx+r10*4], edx                                    ; put the new score here
.Insert_Done:
  ret                                                           ; return to caller

;
; @brief   Shows the list before and after a new score.
;
; @details 65 belongs between 70 and 60.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Scores]                                       ; load address of the list
  mov       edx, COUNT                                          ; load the count
  call      Show_List                                           ; show it
  lea       rcx, [Scores]                                       ; load address of the list
  mov       edx, 65                                             ; load the new score
  call      Insert                                              ; put it in
  lea       rcx, [Scores]                                       ; load address of the list
  mov       edx, COUNT                                          ; load the count
  call      Show_List                                           ; show it again
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 insert.asm
PS> gcc insert.obj -o insert.exe
PS> .\insert.exe
90 70 60 40 20 
90 70 65 60 40 
```

Why from the end? If you begin at the front, you write 60 over the 40 before the 40 is saved. Try it on paper once. This mistake is a classic.

In a list with a million elements an insert at the front moves a million numbers. Arrays are very fast for finding *number 5,000*, and slow for making room. In chapter 41 you will meet a way of storing that is the opposite.

---

## Part 5: Two directions in one line

A map has rows and columns. But memory has only one direction. So we put the rows one after the other:

![Figure](img/WEEK047-FIG03.svg)

*The map on paper, and the same map in memory.*

Before row 2 there are two whole rows with 8 places each. Then come the 3 places in the row itself:

index = row × width + column

**`WEEK047/grid.asm`**

```nasm
Tile_At:
.Tile_At_Load:
  imul      eax, edx, WIDTH                                     ; places in all rows above
  add       eax, ecx                                            ; add the column
  lea       r10, [Map]                                          ; load address of the map
  movzx     eax, byte [r10+rax]                                 ; load the letter
  ret                                                           ; return to caller
```

You will meet this formula again and again. The screen is such a map, and each point is an element. A texture on a wall is one, too. In chapter 20 you used it for a tile without knowing how important it is.

> **Look deeper**
>
> Why do we put the rows one after the other, and not the columns? Both are possible. But remember the cache from chapter 10. Memory comes in pieces of 64 bytes. If you go through a picture row by row, the next point is already there. If you go column by column, each step jumps to another piece. The same work can then take many times longer. Doom’s walls were stored column by column, because Doom **drew** walls column by column. Store data in the order in which you use it.

---

## Part 6: The code of this lesson

**`WEEK047/insert.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

COUNT                         equ 5                             ; how many scores there are

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Form:
  db        "%d ", 0                                            ; one number
Scores:
  dd        90, 70, 60, 40, 20                                  ; five scores, highest first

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
; @brief   Puts a score at its place and moves the smaller ones.
;
; @details It begins at the end. The lowest score falls out of the list.
;
; @param   rcx  address of the list
; @param   edx  the new score
; @retval  None
;
Insert:
.Insert_Start:
  mov       r10d, COUNT-1                                       ; begin with the last place
  cmp       edx, [rcx+r10*4]                                    ; is it better than the last one?
  jle       .Insert_Done                                        ; no, it does not get into the list
.Insert_Next:
  cmp       r10d, 0                                             ; is this the first place?
  je        .Insert_Store                                       ; yes, nothing is before it
  mov       eax, [rcx+r10*4-4]                                  ; load the score before this place
  cmp       eax, edx                                            ; compare it with the new one
  jge       .Insert_Store                                       ; it may stay, stop here
  mov       [rcx+r10*4], eax                                    ; move it one place back
  dec       r10d                                                ; go one place forward
  jmp       .Insert_Next                                        ; look at the next one
.Insert_Store:
  mov       [rcx+r10*4], edx                                    ; put the new score here
.Insert_Done:
  ret                                                           ; return to caller

;
; @brief   Shows the list before and after a new score.
;
; @details 65 belongs between 70 and 60.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Scores]                                       ; load address of the list
  mov       edx, COUNT                                          ; load the count
  call      Show_List                                           ; show it
  lea       rcx, [Scores]                                       ; load address of the list
  mov       edx, 65                                             ; load the new score
  call      Insert                                              ; put it in
  lea       rcx, [Scores]                                       ; load address of the list
  mov       edx, COUNT                                          ; load the count
  call      Show_List                                           ; show it again
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

> **Try it**
>
> 1. Put 95 into the list, then 10. What happens each time?
> 2. Change the list of `list` to six scores. Which lines of the code do you have to change?
> 3. Use `gdb`, stop in `Insert` and look at the list with `x/5dw` and the address of `Scores` after each move.

---

## Part 7: Common mistakes

- **The step is missing or wrong**, `[rbx+rcx]` for dwords.
- **One element too many.** Five elements have the numbers 0 to 4.
- **`ecx` has garbage in its upper half.** An index in brackets always uses the whole register. Load it with a 32-bit instruction, which clears the upper half.
- **`movzx` forgotten** when bytes or words are loaded into a large register.

See every line of the programs of this chapter at work in [WEEK047a.md](WEEK047a.md).

---

## Part 8: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Calculate the address

A list begins at `0x2000`.

| **Elements** | **Index** | **Address** |
| ------------ | --------- | ----------- |
| bytes        |           |             |
| words        |           |             |
| dwords       |           |             |
| qwords       |           |             |

Use index 5 in the first two rows, and index 10 in the last two.

### 2. Put the lines in order

The program adds four coins. Also find the right place for the label `.main_Next`.

```nasm
[  ]  inc       ecx
[  ]  xor       eax, eax
[  ]  jl        .main_Next
[  ]  add       eax, [rbx+rcx*4]
[  ]  lea       rbx, [Coins]
[  ]  cmp       ecx, 4
[  ]  xor       ecx, ecx
```

### 3. Fill the gaps

The walks are stored as words. Together they are 400 steps.

```nasm
lea       rbx, [Steps]              ; load address of the list
xor       eax, eax                  ; nothing is added yet
xor       ecx, ecx                  ; begin with number 0
movzx     edx, _____ [rbx+rcx*2]    ; load one walk
add       eax, edx                  ; add it
inc       _____                     ; go to the next one
cmp       ecx, _____                ; compare with the count
jl        .main_Next                ; repeat for all
```

### 4. Be the repair shop

The program should show the second key, 2. What does it show, and why exactly this number? Draw the bytes.

**`WEEK047/broken.asm`**

```nasm
Keys:
  dd        1, 2, 3                                             ; three keys
```

```nasm
  lea       rbx, [Keys]                                         ; load address of the list
  mov       ecx, 1                                              ; load the number of the key
  mov       edx, [rbx+rcx]                                      ; load the key
```

### 5. The map in one line

A map is 12 places wide and 6 rows high.

1. Which index has row 4, column 7?
2. Which row and column has index 40?
3. Which index is directly below index 40? Which one is to its left?

### 6. Counting

Write `count.asm`: how many of the five scores are 50 or more?

### 7. Turn it around

Write `reverse.asm` with a function that turns a list around in its own place, without a second list. Hint: two numbers walk towards each other. What happens in the middle if the count is odd?

### 8. For the game

In chapter 29 your player could walk through walls, because there were none. Now build the map into the program. Before each step, calculate the new place, look into the map, and only go there if it is free. Put the question into a function `Is_Wall`. This is the first real **collision** of your life as a game programmer. In the 3D engine the walls are lines and no letters, but the idea stays: **first ask, then move.**

The finished program is `walls.asm`. It takes its steps from a text, so that it can be tested.

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 9: Review

1. Why does the first element have the index 0?
2. What do you multiply the index with?
3. Why must a function get the count of a list, too?
4. Why do you begin at the end when you make room in a list?
5. Write the formula for the index in a map.
6. What happens if you read element 5 of a list with five elements?
7. *Chapter 20:* Which numbers may stand behind the star in brackets?
8. *Chapter 10:* How many bytes come from memory at once?
9. *Chapter 32:* Why is it a mistake to begin the search for the highest number with 0?

---

## Part 10: The Programs of This Week

All programs of this chapter lie in the folder `WEEK047`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK047
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [count.asm](count.asm) | Solution: how many scores are good enough? *(solution of an exercise)* |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [gaps.asm](gaps.asm) | Exercise: this program has gaps in the book. *(solution of an exercise)* |
| [grid.asm](grid.asm) | A map with rows and columns in one long list. |
| [highest.asm](highest.asm) | Finds the highest number of a list. |
| [insert.asm](insert.asm) | Puts a new score into a sorted list. |
| [list.asm](list.asm) | Shows every number of a list, and its address. |
| [order.asm](order.asm) | Exercise: the lines of this program are mixed in the book. *(solution of an exercise)* |
| [reverse.asm](reverse.asm) | Solution: turns a list around. *(solution of an exercise)* |
| [sizes.asm](sizes.asm) | Loads number 3 of four lists with four sizes. |
| [walls.asm](walls.asm) | Solution: the player can not walk through walls. *(solution of an exercise)* |

Build a program and run it like this:

```powershell
PS> nasm -f win64 broken.asm
PS> gcc broken.obj -o broken.exe
PS> .\broken.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK047a.md](WEEK047a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [34-arrays.pdf](../textbook/steps/34-arrays.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. address = start + index times size.
2. The first element has index 0.
3. Bytes, words, dwords and qwords need the steps 1, 2, 4 and 8.
4. To insert, move the elements from the end.
5. index = row times width plus column.

---

## Glossary

|               |                                                              |
| ------------- | ------------------------------------------------------------ |
| **array**     | Many elements of the same size, one directly after the other. |
| **element**   | One thing in an array.                                       |
| **index**     | The number of an element. It says how many lie before it.    |
| **collision** | The question if something is in the way.                     |

---

## Additional Resources

- [Slides of this week](WEEK047-SLIDES.pdf)
- [Every step in GDB](WEEK047a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/34-arrays.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 46](../WEEK046/WEEK046.md) | [All weeks](../README.md#syllabus) | [Week 48](../WEEK048/WEEK048.md)
