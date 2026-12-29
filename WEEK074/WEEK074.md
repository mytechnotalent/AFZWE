# Week 74: Vectors: Length, Dot Product and Cross Product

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

- Say what a vector is, and calculate with it
- Measure how long an arrow is
- Find out whether an enemy looks at you
- Tell left from right with one multiplication more

This week belongs to **Chapter 52: Vectors: arrows made of numbers** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 73

Last week was about *Angles, Sine and Cosine: Calculating Them Yourself and Going Back*. You should be able to explain these sentences in your own words:

- A short formula is exact enough for a game
- Bring the angle into a small range first
- `atan2` turns two distances into an angle
- Use it to let an enemy look at the player

---

How far away is the enemy? Is it in front of me or behind me? On which side of the wall am I? Every 3D game asks such questions thousands of times per second. All of them have the same answer: draw an arrow, and calculate with it.

---

## Part 1: What a vector is

A vector is an arrow. It has a direction and a length, and it is written with two numbers: **how far to the east and how far to the north.** You know such pairs already. In chapter 49 the way of the player was one.

![Figure](img/WEEK074-FIG01.svg)

*The vector (4, 3).*

A place on the map is a pair of numbers, too. What is the difference? A place says **where**, a vector says **from here to there**. You get a vector from two places by subtracting:

> way = place of the goal − place of the start

If the guard stands at (100, 50) and the player at (400, 250), then the way from the guard to the player is (300, 200). Always **goal minus start**. The other way around you get the way back.

In the sense of the memory, a vector is nothing new at all: two floats, one behind the other, 8 bytes. In 3D there is a third one for the height.

---

## Part 2: How long is an arrow?

You know this from the 2D game. The way to the east, the way to the north and the arrow form a triangle with a right angle. So the rule of Pythagoras gives its length:

**`engine/vector.asm`**

```nasm
.Length_Start:
  mulss     xmm0, xmm0                                          ; X times X
  mulss     xmm1, xmm1                                          ; Y times Y
  addss     xmm0, xmm1                                          ; add both
  sqrtss    xmm0, xmm0                                          ; and the root
  ret                                                           ; return to caller
```

For (4, 3) that is 16 + 9 = 25, and the root of it is 5. `sqrtss` is one instruction, but a slow one: it takes about as long as a division.

### Arrows with the length 1

A hunter runs to the player. Its speed is 90 pixels per second, in **every** direction. The arrow to the player may be 700 pixels long or 20. How do you turn it into a step with the right length?

Divide the arrow by its own length. Then the direction stays, but the length is 1. This is a unit vector. Then multiply it by the length that you want:

```powershell
   30    40   ->   0.600  0.800
    5     0   ->   1.000  0.000
   -2     2   ->  -0.707  0.707
    0  -900   ->   0.000 -1.000
```

Look at the first line: (30, 40) is 50 long, and 30/50 = 0.6. Sine and cosine from the last chapter are nothing else: **(cosine, sine) is the unit vector for an angle.**

> **Watch out**
>
> An arrow of length 0 has no direction. If you divide it by its length, you divide by 0. So always ask first: is it long enough?

---

## Part 3: The dot product

Now the most useful multiplication in all of 3D graphics. Take two arrows. Multiply east by east and north by north, and add both. The result is **one** number, and it is called the dot product:

> (a, b) · (c, d) = a·c + b·d

**`engine/vector.asm`**

```nasm
.Dot_Start:
  mulss     xmm0, xmm2                                          ; X times X
  mulss     xmm1, xmm3                                          ; Y times Y
  addss     xmm0, xmm1                                          ; add both
  ret                                                           ; return to caller
```

What does this number say? It tells you **how much two arrows agree**:

![Figure](img/WEEK074-FIG02.svg)

*The same way, square to each other, against each other.*

Why is that so? Take the arrow (1, 0) to the east. Its dot product with (c, d) is just c, the way to the east. If c is above 0, the second arrow goes to the east as well. **The dot product measures how far one arrow goes in the direction of the other one.** And this stays true if you turn both arrows together.

If the first arrow is a unit vector, the number is even a real distance: so many units forward. Remember this sentence. The whole next chapter is built on it.

---

## Part 4: Does the guard see me?

The guard looks in one direction: arrow one. The way from the guard to you: arrow two. If the dot product is above 0, you are in front of the guard. If not, you are behind it, and you may sneak past.

**`WEEK074/sight.asm`**

```nasm
  cvtsi2ss  xmm2, ebx                                           ; load X of the point
  subss     xmm2, [Guard_X]                                     ; way from the guard, across
  movss     [Way_X], xmm2                                       ; keep it
  cvtsi2ss  xmm3, r12d                                          ; load Y of the point
  subss     xmm3, [Guard_Y]                                     ; way from the guard, down
  movss     [Way_Y], xmm3                                       ; keep it
  mov       r14d, GRAY                                          ; expect that it is not seen
  movss     xmm0, [Look_X]                                      ; load where it looks, across
  movss     xmm1, [Look_Y]                                      ; load where it looks, down
  call      Dot                                                 ; do both arrows agree?
  xorps     xmm1, xmm1                                          ; load 0
  comiss    xmm0, xmm1                                          ; is the result above 0?
  jbe       .main_Draw                                          ; branch if not
  mov       r14d, GREEN                                         ; it is in front
```

The program asks this question for 160 points:

![sight](sight.png)

*The guard sees the green points. The border stands square on the red line. That is where the dot product is 0.*

> **Stop and predict**
>
> Half of the world is a lot for a pair of eyes. How could the guard see only a narrow part in front of it? You know how to measure how much two arrows agree…

You compare the dot product with something larger than 0. If the first arrow has the length 1, then the dot product is the length of the second arrow times the cosine of the angle between them. For a cone of 45 degrees to each side, the cosine must be above 0.7071. This will be one of your tasks.

---

## Part 5: On which side?

There is a second product, and it tells left from right. Take east times north, minus north times east. This is the cross product:

> (a, b) × (c, d) = a·d − b·c

Above 0, the second arrow points to the **left** of the first one. Below 0, it points to the right. At 0 they lie on one line.

**`engine/vector.asm`**

```nasm
.Cross_Start:
  mulss     xmm0, xmm3                                          ; X times Y
  mulss     xmm1, xmm2                                          ; Y times X
  subss     xmm0, xmm1                                          ; the difference
  ret                                                           ; return to caller
```

Every line on a map has two sides. On which one is the player? The arrow of the line, the arrow from its start to the player, one cross product: done. In chapter 58 this question will be asked a dozen times for every single step.

Look at all three functions at work. The first arrow is always (10, 0), to the east:

**`WEEK074/table.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Cross                                                    ; finds the side of an arrow
extern Dot                                                      ; measures how two arrows agree
extern Length                                                   ; measures the length of an arrow
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Form:
  db        "%5.0f %5.0f   length %5.1f"                        ; the first half of a line
  db        "   dot %6.0f   cross %6.0f", 10, 0                 ; and the second half
Look:
  dd        10.0, 0.0                                           ; arrow to the east
Ways:
  dd        30.0, 40.0, 30.0, -40.0                             ; X and Y of two arrows
  dd        -30.0, 40.0, 50.0, 0.0                              ; two more
  dd        0.0, 50.0, -50.0, 0.0                               ; and the last two
Ways_End:

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
How_Long:
  resd      1                                                   ; length of the arrow
Agree:
  resd      1                                                   ; the dot product
Which_Side:
  resd      1                                                   ; the cross product

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Compares six arrows with one that points to the east.
;
; @details See how the signs change.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 48                                             ; reserve space on the stack
  lea       rbx, [Ways]                                         ; begin with the first arrow
.main_Next:
  movss     xmm0, [rbx]                                         ; load X
  movss     xmm1, [rbx+4]                                       ; load Y
  call      Length                                              ; how long is it?
  movss     [How_Long], xmm0                                    ; keep it
  movss     xmm0, [Look]                                        ; load X of the first arrow
  movss     xmm1, [Look+4]                                      ; load Y of the first arrow
  movss     xmm2, [rbx]                                         ; load X of the second arrow
  movss     xmm3, [rbx+4]                                       ; load Y of the second arrow
  call      Dot                                                 ; do they agree?
  movss     [Agree], xmm0                                       ; keep it
  movss     xmm0, [Look]                                        ; load X of the first arrow
  movss     xmm1, [Look+4]                                      ; load Y of the first arrow
  movss     xmm2, [rbx]                                         ; load X of the second arrow
  movss     xmm3, [rbx+4]                                       ; load Y of the second arrow
  call      Cross                                               ; on which side is it?
  movss     [Which_Side], xmm0                                  ; keep it
  lea       rcx, [Form]                                         ; load address of the line
  cvtss2sd  xmm1, [rbx]                                         ; X with 64 bits
  movq      rdx, xmm1                                           ; the copy for printf
  cvtss2sd  xmm2, [rbx+4]                                       ; Y with 64 bits
  movq      r8, xmm2                                            ; the copy for printf
  cvtss2sd  xmm3, [How_Long]                                    ; the length with 64 bits
  movq      r9, xmm3                                            ; the copy for printf
  cvtss2sd  xmm0, [Agree]                                       ; the dot product with 64 bits
  movsd     [rsp+32], xmm0                                      ; it is place 5
  cvtss2sd  xmm0, [Which_Side]                                  ; the cross product with 64 bits
  movsd     [rsp+40], xmm0                                      ; it is place 6
  call      printf                                              ; show the line
  add       rbx, 8                                              ; go to the next arrow
  lea       rax, [Ways_End]                                     ; load address behind the last one
  cmp       rbx, rax                                            ; compare both
  jb        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 48                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> ..\engine\build.ps1 table
Built: table.exe
PS> .\table.exe
   30    40   length  50.0   dot    300   cross    400
   30   -40   length  50.0   dot    300   cross   -400
  -30    40   length  50.0   dot   -300   cross    400
   50     0   length  50.0   dot    500   cross      0
    0    50   length  50.0   dot      0   cross    500
  -50     0   length  50.0   dot   -500   cross      0
```

(30, 40) is in front and on the left. (30, −40) is in front and on the right. (0, 50) stands square on it: the dot product is 0. And (−50, 0) lies on the same line, but behind: the cross product is 0.

> **Look deeper**
>
> Compare the three functions. They have no jumps, no loops and no memory. They need five to seven instructions each. When a graphics card draws your game, it does mostly this: dot products, billions of them in every second.

---

## Part 6: The code of this lesson

The shortest part of the engine:

**`engine/vector.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

global Length                                                   ; measures the length of an arrow
global Dot                                                      ; measures how two arrows agree
global Cross                                                    ; finds the side of an arrow

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Measures the length of an arrow.
;
; @details It is the rule of Pythagoras.
;
; @param   xmm0  X of the arrow
; @param   xmm1  Y of the arrow
; @retval  xmm0  length
;
Length:
.Length_Start:
  mulss     xmm0, xmm0                                          ; X times X
  mulss     xmm1, xmm1                                          ; Y times Y
  addss     xmm0, xmm1                                          ; add both
  sqrtss    xmm0, xmm0                                          ; and the root
  ret                                                           ; return to caller

;
; @brief   Measures how two arrows agree.
;
; @details Above 0 they point the same way, below 0 against each other.
;
; @param   xmm0  X of the first arrow
; @param   xmm1  Y of the first arrow
; @param   xmm2  X of the second arrow
; @param   xmm3  Y of the second arrow
; @retval  xmm0  the dot product
;
Dot:
.Dot_Start:
  mulss     xmm0, xmm2                                          ; X times X
  mulss     xmm1, xmm3                                          ; Y times Y
  addss     xmm0, xmm1                                          ; add both
  ret                                                           ; return to caller

;
; @brief   Finds the side of an arrow.
;
; @details Above 0 the second arrow points to the left of the first one.
;
; @param   xmm0  X of the first arrow
; @param   xmm1  Y of the first arrow
; @param   xmm2  X of the second arrow
; @param   xmm3  Y of the second arrow
; @retval  xmm0  the cross product
;
Cross:
.Cross_Start:
  mulss     xmm0, xmm3                                          ; X times Y
  mulss     xmm1, xmm2                                          ; Y times X
  subss     xmm0, xmm1                                          ; the difference
  ret                                                           ; return to caller
```

And the program with the guard:

**`WEEK074/sight.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Close_Screen                                             ; closes the window
extern Dot                                                      ; measures how two arrows agree
extern DrawLine                                                 ; draws a line
extern DrawRectangle                                            ; draws a filled box
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Show_Picture                                             ; shows the finished picture

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "What does the guard see?", 0                       ; title of the window
Guard_X:
  dd        320.0                                               ; place of the guard, across
Guard_Y:
  dd        200.0                                               ; place of the guard, down
Look_X:
  dd        0.8                                                 ; arrow where it looks, across
Look_Y:
  dd        -0.6                                                ; arrow where it looks, down

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Way_X:
  resd      1                                                   ; way to the point, across
Way_Y:
  resd      1                                                   ; way to the point, down

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Asks for 160 points if a guard sees them.
;
; @details The sign of the dot product is the answer.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r14                                                 ; push r14 to the stack
  sub       rsp, 48                                             ; reserve space on the stack
  lea       rcx, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  mov       r12d, 20                                            ; begin at the top
.main_Row:
  mov       ebx, 20                                             ; begin at the left edge
.main_Point:
  cvtsi2ss  xmm2, ebx                                           ; load X of the point
  subss     xmm2, [Guard_X]                                     ; way from the guard, across
  movss     [Way_X], xmm2                                       ; keep it
  cvtsi2ss  xmm3, r12d                                          ; load Y of the point
  subss     xmm3, [Guard_Y]                                     ; way from the guard, down
  movss     [Way_Y], xmm3                                       ; keep it
  mov       r14d, GRAY                                          ; expect that it is not seen
  movss     xmm0, [Look_X]                                      ; load where it looks, across
  movss     xmm1, [Look_Y]                                      ; load where it looks, down
  call      Dot                                                 ; do both arrows agree?
  xorps     xmm1, xmm1                                          ; load 0
  comiss    xmm0, xmm1                                          ; is the result above 0?
  jbe       .main_Draw                                          ; branch if not
  mov       r14d, GREEN                                         ; it is in front
.main_Draw:
  lea       ecx, [rbx-5]                                        ; its left edge
  lea       edx, [r12-5]                                        ; its top edge
  mov       r8d, 10                                             ; load the width
  mov       r9d, 10                                             ; load the height
  mov       dword [rsp+32], r14d                                ; load the color
  call      DrawRectangle                                       ; draw the point
  add       ebx, 40                                             ; go to the right
  cmp       ebx, WIDTH                                          ; compare with the right edge
  jb        .main_Point                                         ; repeat for the whole row
  add       r12d, 40                                            ; go to the next row
  cmp       r12d, HEIGHT                                        ; compare with the bottom edge
  jb        .main_Row                                           ; repeat for all rows
  mov       ecx, 312                                            ; left edge of the guard
  mov       edx, 192                                            ; top edge of the guard
  mov       r8d, 16                                             ; load the width
  mov       r9d, 16                                             ; load the height
  mov       dword [rsp+32], RED                                 ; load the color
  call      DrawRectangle                                       ; draw the guard
  mov       ecx, 320                                            ; load X of the guard
  mov       edx, 200                                            ; load Y of the guard
  mov       r8d, 360                                            ; load X of the end
  mov       r9d, 170                                            ; load Y of the end
  mov       dword [rsp+32], RED                                 ; load the color
  call      DrawLine                                            ; draw where it looks
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 48                                             ; release the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

> **Try it**
>
> 1. Let the guard look to the left. Which two numbers do you change?
> 2. Make the arrow of the guard ten times as long: 8.0 and −6.0. What changes in the picture? Why?
> 3. What is the dot product of an arrow with itself? Try it with (3, 4).

---

## Part 7: Common mistakes

- **Goal and start are swapped.** Then the enemy runs away from you.
- **A place is used as an arrow.** Without the subtraction, all arrows begin at the corner of the map and not at the guard.
- **The diagonal way is faster.** One step to the right and one step up are together 1.41 steps. Make a unit vector first.
- **Left and right are swapped on the screen.** There Y grows downward, so everything is a mirror picture. On the map it is right.
- **Dot and cross are mixed up.** Remember: *dot* is front or back, *cross* is left or right.

See every line of the programs of this chapter at work in [WEEK074a.md](WEEK074a.md).

---

## Part 8: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. By hand

Fill in the table. The first arrow is always (2, 1).

| ****Second arrow**** | ****Dot**** | ****Cross**** | ****Front or back?**** | ****Left or right?**** |
| -------------------- | ----------- | ------------- | ---------------------- | ---------------------- |
| (3, 1)               |             |               |                        |                        |
| (−1, 2)              |             |               |                        |                        |
| (−4, −2)             |             |               |                        |                        |
| (1, −3)              |             |               |                        |                        |

### 2. Goal minus start

A guard stands at (300, 200), the player at (180, 360). **a)** What is the way from the guard to the player? **b)** How long is it? **c)** What is the unit vector? **d)** Where is the guard after a step of 50 units to the player?

### 3. Fill the gaps

This is `Cross`, but words are missing.

`mulss` `xmm0, `\_\_\_\_\_\_\_\_

`mulss` `xmm1, `\_\_\_\_\_\_\_\_

\_\_\_\_\_\_\_\_ `xmm0, xmm1`

\_\_\_\_\_\_\_\_

Then say in one sentence what the first line multiplies.

### 4. Be the repair shop

In `broken.asm` the guard sees points far behind its back. The border goes through the **upper left corner of the window**. One step is missing. Which one?

![broken](broken.png)

*The border has the right direction but the wrong place.*

### 5. Arrows of length 1

Write `unit.asm`. It divides the arrows (30, 40), (5, 0), (−2, 2) and (0, −900) by their length and prints the result.

### 6. Left and right

Write `side.asm`: points on the left of the guard are green, those on the right are red. Be careful with the upside-down screen.

![side](side.png)

![cone](cone.png)

*Task 6 on the left, task 7 on the right.*

### 7. A real pair of eyes

Write `cone.asm`. The guard sees only 45 degrees to each side, and only 220 pixels far. First measure the way with `Length`. Then compare the dot product with the length times 0.7071.

### 8. For the game

Write `hunter.asm`: you move a green square with the arrow keys, and a red one hunts you with 90 pixels per second. It must be equally fast in every direction, and it must stop when it touches you. Then add the pair of eyes from task 7: the hunter only runs when it sees you, and it keeps looking in the direction of its last step. You have invented the brain of an enemy. In chapter 65 it gets a body.

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 9: Review

1. Which two numbers make a vector?
2. How do you get the way from one place to another one?
3. What is a unit vector, and how do you make one?
4. What does the sign of the dot product say?
5. What does the sign of the cross product say?
6. What is the dot product of two arrows that stand square on each other?
7. *Chapter 51:* Which unit vector belongs to the angle 90 degrees?
8. *Chapter 43:* Which jump do you use after `comiss` for “above”?
9. *Chapter 44:* How many floats does `mulps` multiply at once?

---

## Part 10: The Programs of This Week

All programs of this chapter lie in the folder `WEEK074`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK074
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | A program with a mistake: the guard sees the wrong points. |
| [cone.asm](cone.asm) | Solution: the guard sees only a cone with 90 degrees, 220 pixels far. *(solution of an exercise)* |
| [fixed.asm](fixed.asm) | Solution: first comes the way from the guard to the point. *(solution of an exercise)* |
| [hunter.asm](hunter.asm) | Solution: a hunter that is equally fast in every direction. *(solution of an exercise)* |
| [side.asm](side.asm) | Solution: green points are on the left, red ones on the right. *(solution of an exercise)* |
| [sight.asm](sight.asm) | A guard sees what is in front of it. |
| [table.asm](table.asm) | Length, dot product and cross product of some arrows. |
| [unit.asm](unit.asm) | Solution: makes arrows that are one unit long. |

A program with the 3D engine is built by the script of the engine:

```powershell
PS> ..\engine\build.ps1 broken
PS> .\broken.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK074a.md](WEEK074a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [52-vectors.pdf](../textbook/steps/52-vectors.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. A vector is a way, not a place.
2. goal minus start gives the way.
3. The length comes from Pythagoras.
4. The dot product says how much two arrows agree.
5. The sign of the cross product says left or right.

---

## Glossary

|                   |                                                              |
| ----------------- | ------------------------------------------------------------ |
| **vector**        | An arrow, written as a way to the east and a way to the north. |
| **unit vector**   | An arrow with the length 1.                                  |
| **dot product**   | One number that says how much two arrows agree.              |
| **cross product** | One number that says on which side an arrow points.          |

---

## Additional Resources

- [Slides of this week](WEEK074-SLIDES.pdf)
- [Every step in GDB](WEEK074a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/52-vectors.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 73](../WEEK073/WEEK073.md) | [All weeks](../README.md#syllabus) | [Week 75](../WEEK075/WEEK075.md)
