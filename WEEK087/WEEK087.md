# Week 87: Collision: Walls That Stop You and Stairs That Carry You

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

- Find the place on a wall that is nearest
- Say whether a body fits between a floor and a ceiling
- Slide along a wall instead of sticking to it
- Let things fall like in reality

This week belongs to **Chapter 61: Walls that stop you, and stairs** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 86

Last week was about *Looking and Walking: Your Feet, Your Head, Your Mouse*. You should be able to explain these sentences in your own words:

- Two keys that are pressed together cancel each other out
- Forward is cosine and sine of the angle
- Sideways is the same arrow, turned by a quarter
- Without a correction the diagonal is too fast
- Mouse movement is already a way, so do not multiply it by time

---

A ghost can walk through walls. You can’t, and that is what makes a map a **place**. In the 2D game, a wall was a full box. Here walls have every direction. And the player should be able to climb a step, too, but not a table.

---

## Part 1: The nearest place

Think of the player as a circle with the radius 16. When does the circle touch a wall? If the **nearest place** of the wall is less than 16 away. So we need this place.

You are standing next to a long wall. The nearest place is straight beside you. But if you stand beyond its end, the nearest place is the end itself:

![Figure](img/WEEK087-FIG01.svg)

*The red points are the nearest ones.*

How do you calculate it? With the dot product from chapter 52. Take the wall as an arrow, and the way from its start to you as a second arrow. The dot product tells how far they go in the same direction. Divided by the square of the length, it becomes a **part** of the wall: 0 is the start, 1 is the end, 0.5 the middle. If it is less than 0, take 0. If it is more than 1, take 1:

**`engine/solid.asm`**

```nasm
  mulss     xmm2, xmm0                                          ; X times X
  mulss     xmm3, xmm1                                          ; Y times Y
  addss     xmm2, xmm3                                          ; how far they agree
  movaps    xmm4, xmm0                                          ; copy X
  mulss     xmm4, xmm4                                          ; its square
  movaps    xmm5, xmm1                                          ; copy Y
  mulss     xmm5, xmm5                                          ; its square
  addss     xmm4, xmm5                                          ; square of the length
  divss     xmm2, xmm4                                          ; which part of the line is it?
  xorps     xmm3, xmm3                                          ; load 0
  maxss     xmm2, xmm3                                          ; not before the start
  minss     xmm2, [Whole]                                       ; not behind the end
```

The rest is easy: go this part along the arrow, and measure the way from there to you. We don’t need a square root. **If you only compare, squares are enough**: 10 is less than 16, and 100 is less than 256.

---

## Part 2: May I cross?

Many lines aren’t walls but openings: doors, steps, windows. A body fits through if two things are true:

1. The step up is at most 24 units high.
2. There is enough room for the head.

**`engine/solid.asm`**

```nasm
.Fits_Start:
  xor       eax, eax                                            ; expect no
  movaps    xmm2, xmm0                                          ; copy the floor
  subss     xmm2, [rcx+Body.z]                                  ; how high is the step?
  comiss    xmm2, [Step_Height]                                 ; compare with the highest one
  ja        .Fits_Done                                          ; branch if it is too high
  movaps    xmm2, xmm0                                          ; copy the floor
  maxss     xmm2, [rcx+Body.z]                                  ; the feet are never below it
  addss     xmm2, [rcx+Body.height]                             ; here the head will be
  comiss    xmm2, xmm1                                          ; compare with the ceiling
  ja        .Fits_Done                                          ; branch if it is too low
  mov       eax, 1                                              ; yes, it fits
.Fits_Done:
```

> **Stop and predict**
>
> The feet of the player are at the height 0. The player is 56 units high. Which of these rooms can the player enter? **a)** floor 16, ceiling 128 **b)** floor 32, ceiling 128 **c)** floor 24, ceiling 72 **d)** floor −100, ceiling 60

**a)** yes. **b)** no, the step is too high. **c)** no: 24 + 56 = 80 is more than 72. **d)** yes! Nobody asks how deep it goes down. You fall.

`Can_Stand` asks this for all lines that touch the circle. On the way it notes the **highest** floor and the **lowest** ceiling under and over the body. So you can stand at an edge with half a foot and not fall.

A closed door needs no special case: its ceiling lies on the floor, so no head fits. A lift that is up is simply a high step.

---

## Part 3: Sliding

Suppose you run into a wall at an angle. The way can’t be completed. What now?

The simplest answer is: stay where you are. But this feels terrible. You stick to every wall like chewing gum. Try it, it is one of the tasks.

It is better to divide the way into two parts: one goes **into** the wall, the other one **along** it. Throw away the first one and go the second:

![Figure](img/WEEK087-FIG02.svg)

*The red part falls away. The blue one remains.*

Again the dot product does the work. The arrow from you to the nearest place on the wall points **into** the wall. The dot product tells how much of the way goes there. This part is taken away, and that is all of `Slide`:

**`engine/solid.asm`**

```nasm
  divss     xmm0, xmm1                                          ; which part of the arrow is it?
  mulss     xmm4, xmm0                                          ; this part, X
  movss     xmm1, [Way_X]                                       ; load the way, X
  subss     xmm1, xmm4                                          ; take it away
  movss     [Way_X], xmm1                                       ; store the rest
  mulss     xmm5, xmm0                                          ; this part, Y
  movss     xmm1, [Way_Y]                                       ; load the way, Y
  subss     xmm1, xmm5                                          ; take it away
  movss     [Way_Y], xmm1                                       ; store the rest
```

In a corner there are two walls. After sliding along the first one, you may run into the second. So `Move_Body` tries it three times. If even that doesn’t work, you really are in a corner.

---

## Part 4: Falling

Now look down. If the feet are higher than the floor, the body falls. How fast? On earth something that falls gets faster and faster: after one second 10 meters per second, after two seconds 20. So there are **two** sums. The time makes the speed larger, and the speed makes the height smaller:

**`engine/solid.asm`**

```nasm
  movss     xmm1, [rbx+Body.fall]                               ; load how fast it falls
  movss     xmm2, [Gravity]                                     ; load the pull of the earth
  mulss     xmm2, [Step]                                        ; for the time of this picture
  addss     xmm1, xmm2                                          ; it falls faster and faster
  movss     [rbx+Body.fall], xmm1                               ; store it
  mulss     xmm1, [Step]                                        ; units in this picture
  subss     xmm0, xmm1                                          ; the new height
  comiss    xmm0, [Ground]                                      ; compare with the floor
```

Our `Gravity` is 800 units per second, in every second. With 32 units for one meter this would be 25 meters: more than twice as strong as on earth. Nearly all games do this, because real falling looks slow on a screen.

If the feet are **lower** than the floor, there was a step. Then the body stands on it at once. Climbing stairs needs no other code. The eye follows softly, as you know.

---

## Part 5: The code of this lesson

**`engine/solid.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Dot                                                      ; measures how two arrows agree
extern Find_Room                                                ; finds the room at a place
extern Line_List                                                ; all lines of the map
extern Step                                                     ; seconds since the last picture

global Ground                                                   ; highest floor under the body
global Roof                                                     ; lowest ceiling over the body
global Can_Stand                                                ; asks if a body can stand there
global Move_Body                                                ; moves a body along the walls
global Fall_Body                                                ; lets a body stand or fall
global Drop_Body                                                ; puts a body on the floor at once

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Step_Height:
  dd        24.0                                                ; the highest step for a body
Gravity:
  dd        800.0                                               ; faster by this in each second
Whole:
  dd        1.0                                                 ; the end of a line
Touch:
  dd        0.01                                                ; so near counts as the same

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Test_X:
  resd      1                                                   ; place to try, X
Test_Y:
  resd      1                                                   ; place to try, Y
Near_X:
  resd      1                                                   ; nearest place on a line, X
Near_Y:
  resd      1                                                   ; nearest place on a line, Y
Wall_X:
  resd      1                                                   ; where a wall stops the body, X
Wall_Y:
  resd      1                                                   ; where a wall stops the body, Y
Wall_Far:
  resd      1                                                   ; square of the way to that wall
Ground:
  resd      1                                                   ; height
Roof:
  resd      1                                                   ; height
Way_X:
  resd      1                                                   ; what is left of the way, X
Way_Y:
  resd      1                                                   ; what is left of the way, Y
Now_Far:
  resd      1                                                   ; square of the way to this line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Finds the place on a line that is nearest.
;
; @details It is measured from Test_X and Test_Y.
;
; @param   rcx  address of the line
; @retval  xmm0  square of the way there
;
Near_Line:
.Near_Line_Start:
  movss     xmm0, [rcx+Line.x2]                                 ; load the end, X
  subss     xmm0, [rcx+Line.x1]                                 ; the line as an arrow, X
  movss     xmm1, [rcx+Line.y2]                                 ; load the end, Y
  subss     xmm1, [rcx+Line.y1]                                 ; the line as an arrow, Y
  movss     xmm2, [Test_X]                                      ; load X
  subss     xmm2, [rcx+Line.x1]                                 ; arrow from the start to us, X
  movss     xmm3, [Test_Y]                                      ; load Y
  subss     xmm3, [rcx+Line.y1]                                 ; arrow from the start to us, Y
  mulss     xmm2, xmm0                                          ; X times X
  mulss     xmm3, xmm1                                          ; Y times Y
  addss     xmm2, xmm3                                          ; how far they agree
  movaps    xmm4, xmm0                                          ; copy X
  mulss     xmm4, xmm4                                          ; its square
  movaps    xmm5, xmm1                                          ; copy Y
  mulss     xmm5, xmm5                                          ; its square
  addss     xmm4, xmm5                                          ; square of the length
  divss     xmm2, xmm4                                          ; which part of the line is it?
  xorps     xmm3, xmm3                                          ; load 0
  maxss     xmm2, xmm3                                          ; not before the start
  minss     xmm2, [Whole]                                       ; not behind the end
  mulss     xmm0, xmm2                                          ; this part of the arrow, X
  addss     xmm0, [rcx+Line.x1]                                 ; from the start
  movss     [Near_X], xmm0                                      ; store it
  mulss     xmm1, xmm2                                          ; this part of the arrow, Y
  addss     xmm1, [rcx+Line.y1]                                 ; from the start
  movss     [Near_Y], xmm1                                      ; store it
  subss     xmm0, [Test_X]                                      ; way from us, X
  mulss     xmm0, xmm0                                          ; its square
  subss     xmm1, [Test_Y]                                      ; way from us, Y
  mulss     xmm1, xmm1                                          ; its square
  addss     xmm0, xmm1                                          ; the square is enough
  ret                                                           ; return to caller

;
; @brief   Asks if a body fits between two heights.
;
; @details It can climb a step, but it needs room for its head.
;
; @param   rcx  address of the body
; @param   xmm0  height of the floor
; @param   xmm1  height of the ceiling
; @retval  eax  1 if it fits, else 0
;
Fits:
.Fits_Start:
  xor       eax, eax                                            ; expect no
  movaps    xmm2, xmm0                                          ; copy the floor
  subss     xmm2, [rcx+Body.z]                                  ; how high is the step?
  comiss    xmm2, [Step_Height]                                 ; compare with the highest one
  ja        .Fits_Done                                          ; branch if it is too high
  movaps    xmm2, xmm0                                          ; copy the floor
  maxss     xmm2, [rcx+Body.z]                                  ; the feet are never below it
  addss     xmm2, [rcx+Body.height]                             ; here the head will be
  comiss    xmm2, xmm1                                          ; compare with the ceiling
  ja        .Fits_Done                                          ; branch if it is too low
  mov       eax, 1                                              ; yes, it fits
.Fits_Done:
  ret                                                           ; return to caller

;
; @brief   Asks if a body can cross a line.
;
; @details It also keeps the highest floor and the lowest ceiling.
;
; @param   rcx  address of the body
; @param   rdx  address of the line
; @retval  eax  1 if it can, else 0
;
Is_Open:
.Is_Open_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  xor       eax, eax                                            ; expect no
  mov       r10, [rdx+Line.back]                                ; load the other side
  test      r10, r10                                            ; is there one?
  jz        .Is_Open_Pop_Registers                              ; branch if not, it is a wall
  test      dword [rdx+Line.flags], LINE_BLOCKS                 ; does the map forbid it?
  jnz       .Is_Open_Pop_Registers                              ; branch if it does
  mov       r11, [rdx+Line.front]                               ; load the right side
  mov       r10, [r10+Side.sector]                              ; load the room on the left
  mov       r11, [r11+Side.sector]                              ; load the room on the right
  movss     xmm0, [r10+Sector.floor]                            ; load one floor
  maxss     xmm0, [r11+Sector.floor]                            ; the higher one counts
  movss     xmm1, [r10+Sector.ceiling]                          ; load one ceiling
  minss     xmm1, [r11+Sector.ceiling]                          ; the lower one counts
  call      Fits                                                ; does the body fit?
  test      eax, eax                                            ; is the answer no?
  jz        .Is_Open_Pop_Registers                              ; branch if it is
  maxss     xmm0, [Ground]                                      ; the highest floor so far
  movss     [Ground], xmm0                                      ; keep it
  minss     xmm1, [Roof]                                        ; the lowest ceiling so far
  movss     [Roof], xmm1                                        ; keep it
.Is_Open_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Asks if a body can stand there.
;
; @details If not, Wall_X and Wall_Y say what is in the way.
;
; @param   rcx  address of the body
; @param   xmm0  X
; @param   xmm1  Y
; @retval  eax  1 if it can, else 0
;
Can_Stand:
.Can_Stand_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the body
  movss     [Test_X], xmm0                                      ; keep X
  movss     [Test_Y], xmm1                                      ; keep Y
  call      Find_Room                                           ; which room is there?
  mov       ecx, [rax+Sector.floor]                             ; load its floor
  mov       [Ground], ecx                                       ; the highest one so far
  mov       ecx, [rax+Sector.ceiling]                           ; load its ceiling
  mov       [Roof], ecx                                         ; the lowest one so far
  movss     xmm0, [rbx+Body.radius]                             ; load the radius
  mulss     xmm0, xmm0                                          ; its square
  movss     [Wall_Far], xmm0                                    ; only nearer walls count
  mov       r14d, 1                                             ; expect that it can
  mov       r12, [Line_List+List.items]                         ; begin with the first line
  mov       r13d, [Line_List+List.count]                        ; load the number of lines
.Can_Stand_Next:
  mov       rcx, r12                                            ; load the line
  call      Near_Line                                           ; how near is it?
  movss     xmm1, [rbx+Body.radius]                             ; load the radius
  mulss     xmm1, xmm1                                          ; its square
  comiss    xmm0, xmm1                                          ; does the body touch the line?
  jae       .Can_Stand_Skip                                     ; branch if not
  movss     [Now_Far], xmm0                                     ; keep how near it is
  mov       rcx, rbx                                            ; load the body
  mov       rdx, r12                                            ; load the line
  call      Is_Open                                             ; can it cross?
  test      eax, eax                                            ; is the answer yes?
  jnz       .Can_Stand_Skip                                     ; branch if it is
  mov       r14d, 0                                             ; the body can't stand here
  movss     xmm0, [Now_Far]                                     ; how near is this wall?
  comiss    xmm0, [Wall_Far]                                    ; nearer than the ones before?
  jae       .Can_Stand_Skip                                     ; branch if not
  movss     [Wall_Far], xmm0                                    ; keep the nearest one
  mov       rax, [Near_X]                                       ; load both places
  mov       [Wall_X], rax                                       ; here it stops the body
.Can_Stand_Skip:
  add       r12, Line_size                                      ; go to the next line
  dec       r13d                                                ; one less to do
  jnz       .Can_Stand_Next                                     ; repeat for all
  test      r14d, r14d                                          ; did a wall stop it?
  jz        .Can_Stand_No                                       ; branch if one did
  mov       rcx, rbx                                            ; load the body
  movss     xmm0, [Ground]                                      ; load the highest floor
  movss     xmm1, [Roof]                                        ; load the lowest ceiling
  call      Fits                                                ; does it fit between them?
  jmp       .Can_Stand_Pop_Registers                            ; that is the answer
.Can_Stand_No:
  xor       eax, eax                                            ; the answer is no
.Can_Stand_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Takes away the part of the way that goes into a wall.
;
; @details What is left goes along the wall.
;
; @param   rcx  address of the body
; @retval  None
;
Slide:
.Slide_Push_Registers:
  sub       rsp, 56                                             ; reserve space on the stack
  movss     xmm0, [Wall_X]                                      ; load the place on the wall
  subss     xmm0, [rcx+Body.x]                                  ; arrow to the wall, X
  movss     xmm1, [Wall_Y]                                      ; load the place on the wall
  subss     xmm1, [rcx+Body.y]                                  ; arrow to the wall, Y
  movss     xmm2, [Way_X]                                       ; load the way, X
  movss     xmm3, [Way_Y]                                       ; load the way, Y
  movaps    xmm4, xmm0                                          ; keep X of the arrow
  movaps    xmm5, xmm1                                          ; keep Y of the arrow
  call      Dot                                                 ; how much goes into the wall?
  xorps     xmm1, xmm1                                          ; load 0
  comiss    xmm0, xmm1                                          ; is it anything?
  jbe       .Slide_Pop_Registers                                ; branch if not
  movaps    xmm1, xmm4                                          ; copy X of the arrow
  mulss     xmm1, xmm1                                          ; its square
  movaps    xmm2, xmm5                                          ; copy Y of the arrow
  mulss     xmm2, xmm2                                          ; its square
  addss     xmm1, xmm2                                          ; square of the length
  maxss     xmm1, [Touch]                                       ; never divide by 0
  divss     xmm0, xmm1                                          ; which part of the arrow is it?
  mulss     xmm4, xmm0                                          ; this part, X
  movss     xmm1, [Way_X]                                       ; load the way, X
  subss     xmm1, xmm4                                          ; take it away
  movss     [Way_X], xmm1                                       ; store the rest
  mulss     xmm5, xmm0                                          ; this part, Y
  movss     xmm1, [Way_Y]                                       ; load the way, Y
  subss     xmm1, xmm5                                          ; take it away
  movss     [Way_Y], xmm1                                       ; store the rest
.Slide_Pop_Registers:
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Moves a body along the walls.
;
; @details It tries the way three times, each time along the last wall.
;
; @param   rcx  address of the body
; @param   xmm0  way, X
; @param   xmm1  way, Y
; @retval  eax  1 if it moved, else 0
;
Move_Body:
.Move_Body_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the body
  movss     [Way_X], xmm0                                       ; keep the way, X
  movss     [Way_Y], xmm1                                       ; keep the way, Y
  mov       r12d, 3                                             ; three tries
.Move_Body_Try:
  mov       rcx, rbx                                            ; load the body
  movss     xmm0, [rbx+Body.x]                                  ; load X
  addss     xmm0, [Way_X]                                       ; here it wants to be
  movss     xmm1, [rbx+Body.y]                                  ; load Y
  addss     xmm1, [Way_Y]                                       ; here it wants to be
  call      Can_Stand                                           ; can it stand there?
  test      eax, eax                                            ; is the answer yes?
  jnz       .Move_Body_Go                                       ; branch if it is
  mov       rcx, rbx                                            ; load the body
  call      Slide                                               ; go along the wall instead
  dec       r12d                                                ; one try less
  jnz       .Move_Body_Try                                      ; repeat
  xor       eax, eax                                            ; it stays where it is
  jmp       .Move_Body_Pop_Registers                            ; done
.Move_Body_Go:
  mov       rax, [Test_X]                                       ; load X and Y at once
  mov       [rbx+Body.x], rax                                   ; the body is there now
  mov       eax, 1                                              ; it moved
.Move_Body_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Lets a body stand or fall.
;
; @details A step up is climbed at once.
;
; @param   rcx  address of the body
; @retval  None
;
Fall_Body:
.Fall_Body_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the body
  movss     xmm0, [rbx+Body.x]                                  ; load X
  movss     xmm1, [rbx+Body.y]                                  ; load Y
  call      Can_Stand                                           ; find the floor under it
  movss     xmm0, [rbx+Body.z]                                  ; load the height of the feet
  comiss    xmm0, [Ground]                                      ; compare with the floor
  jbe       .Fall_Body_Land                                     ; branch if it stands
  movss     xmm1, [rbx+Body.fall]                               ; load how fast it falls
  movss     xmm2, [Gravity]                                     ; load the pull of the earth
  mulss     xmm2, [Step]                                        ; for the time of this picture
  addss     xmm1, xmm2                                          ; it falls faster and faster
  movss     [rbx+Body.fall], xmm1                               ; store it
  mulss     xmm1, [Step]                                        ; units in this picture
  subss     xmm0, xmm1                                          ; the new height
  comiss    xmm0, [Ground]                                      ; compare with the floor
  ja        .Fall_Body_Store                                    ; branch if it is still in the air
.Fall_Body_Land:
  movss     xmm0, [Ground]                                      ; stand on the floor
  mov       dword [rbx+Body.fall], 0                            ; it does not fall any more
.Fall_Body_Store:
  movss     [rbx+Body.z], xmm0                                  ; store the height
.Fall_Body_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Puts a body on the floor at once.
;
; @details It is used when the game begins.
;
; @param   rcx  address of the body
; @retval  None
;
Drop_Body:
.Drop_Body_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the body
  movss     xmm0, [rbx+Body.x]                                  ; load X
  movss     xmm1, [rbx+Body.y]                                  ; load Y
  call      Find_Room                                           ; which room is there?
  mov       eax, [rax+Sector.floor]                             ; load its floor
  mov       [rbx+Body.z], eax                                   ; stand on it
.Drop_Body_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller
```

**`WEEK087/solid.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern Draw_Floors                                              ; draws all floors and ceilings
extern Draw_Walls                                               ; draws all walls of the map
extern Drop_Body                                                ; puts a body on the floor at once
extern Fall_Body                                                ; lets a body stand or fall
extern Load_Colors                                              ; loads the 256 colors of the game
extern Load_Light                                               ; builds our shader
extern Load_Map                                                 ; loads all lists of a map
extern Load_Pictures                                            ; loads all pictures of the map
extern Make_Floors                                              ; cuts the whole map into pieces
extern Move_Body                                                ; moves a body along the walls
extern Move_X                                                   ; way to go in this picture, X
extern Move_Y                                                   ; way to go in this picture, Y
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Place_Player                                             ; puts the player on the start
extern Player                                                   ; the player as a body
extern Set_Eye                                                  ; puts the eye above the player
extern Show_Picture                                             ; shows the finished picture
extern Start_Light                                              ; lets our shader draw
extern Start_View                                               ; lets the card draw the view
extern Stop_Light                                               ; lets the usual shader draw
extern Stop_View                                                ; goes back to flat drawing
extern Turn_Player                                              ; turns the player
extern Walk_Player                                              ; finds the way of the player

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Solid", 0                                          ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
File_Map:
  db        "../wads/book.wad", 0                               ; our map
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Walks through the map with a real body.
;
; @details Walls stop the player, and steps can be climbed.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 56                                             ; reserve space on the stack
  lea       rcx, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
  lea       rcx, [File_Base]                                    ; load the name of the file
  call      Add_Wad                                             ; colors, things and sounds
  lea       rcx, [File_Pictures]                                ; load the name of the file
  call      Add_Wad                                             ; pictures for walls and floors
  lea       rcx, [File_Map]                                     ; load the name of the file
  call      Add_Wad                                             ; the map
  call      Load_Colors                                         ; load the colors
  lea       rcx, [Name_Of_Map]                                  ; load the name of the map
  call      Load_Map                                            ; load all lists
  test      eax, eax                                            ; did it work?
  jz        .main_Close                                         ; branch if not
  call      Make_Floors                                         ; cut the floors
  call      Load_Pictures                                       ; load the pictures
  call      Load_Light                                          ; build the shader
  call      Place_Player                                        ; go to the start
  lea       rcx, [Player]                                       ; load the player
  call      Drop_Body                                           ; stand on the floor
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  call      Turn_Player                                         ; where does the player look?
  call      Walk_Player                                         ; where does the player go?
  lea       rcx, [Player]                                       ; load the player
  movss     xmm0, [Move_X]                                      ; load the way, X
  movss     xmm1, [Move_Y]                                      ; load the way, Y
  call      Move_Body                                           ; go there, if there is room
  lea       rcx, [Player]                                       ; load the player
  call      Fall_Body                                           ; stand on the floor, or fall
  call      Set_Eye                                             ; the eye follows
  call      Start_View                                          ; now corners are places on the map
  call      Start_Light                                         ; our shader draws
  call      Draw_Walls                                          ; draw all walls
  call      Draw_Floors                                         ; draw floors and ceilings
  call      Stop_Light                                          ; the usual shader draws
  call      Stop_View                                           ; now corners are pixels again
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

![solid](solid.png)

*The player has walked against this wall and slides along it.*

> **Try it**
>
> 1. Walk along a wall at different angles. When are you quick, and when are you slow? Why?
> 2. Change `Step_Height` to 64.0. Where can you go now?
> 3. Change `Gravity` to 100.0. Go up the stairs and walk down. Where could that be?

---

## Part 6: Common mistakes

- **The body is already in the wall.** Then no way is allowed, and it is stuck forever. So nothing may ever be put into a wall, also not by a map or by a new thing.
- **Dividing by 0.** A line with the length 0, or a body that stands exactly on a wall. `maxss` with a small number helps.
- **The walk is longer than the wall is thick.** If a body goes 100 units in one picture, it jumps over a thin wall. So `Next_Picture` never lets `Step` get too large.
- **Only the middle is tested.** Then half of your body sticks in the wall.

See every line of the programs of this chapter at work in [WEEK087a.md](WEEK087a.md).

---

## Part 7: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Which part?

A wall goes from (0, 0) to (100, 0). You are at (30, 40), then at (−30, 40), then at (150, 40). Where is the nearest place in each case, and how far is it?

### 2. Does it fit?

The feet are at 64, the body is 56 high. Say yes or no, and why.

| **Floor, ceiling** | **Fits?** |
| ------------------ | --------- |
| 64, 128            |           |
| 80, 128            |           |
| 88, 160            |           |
| 96, 224            |           |
| 0, 100             |           |
| 0, 120             |           |

### 3. Fall on paper

A body falls from the height 200. Gravity is 800, and one picture lasts 0.1 seconds. After picture 1, the speed is 80 and the height is 192. Fill in the next pictures. When does it land?

| **Picture** | **Speed** | **Height** |
| ----------- | --------- | ---------- |
| 2           |           |            |
| 3           |           |            |
| 4           |           |            |
| 5           |           |            |

### 4. Be the repair shop

In `broken.asm` the player can climb the first step but not the second one. The walls work. Which call is missing, and why does the first step work without it?

![broken](broken.png)

![fixed](fixed.png)

*Stuck in the stairs, and at the top.*

### 5. Ask the map

Write `stand.asm`, a program without a window. It tries six places with `Can_Stand` and prints 1 or 0. Take the place of the start, one near a wall, one in the closed door, one in the hall, and one on the lift.

```powershell
PS> ..\engine\build.ps1 stand
Built: stand.exe
PS> .\stand.exe
   96   192   1
   10   192   0
  536   192   0
  880   256   1
 1264   256   0
   48    48   1
```

### 6. Chewing gum

Write `sticky.asm`: the player goes the whole way or not at all. You need only `Can_Stand`. Then play both versions for a minute. Now you know why everybody slides.

### 7. Jump

Classic Doom has no jump, but your engine can have one. Write `jump.asm`. A jump is a fall with a speed below zero: when the space bar (32) is pressed and the feet are on the ground, `Body.fall` becomes −300. Lift the feet by 0.1 first. Why is this necessary? And how high does the player get?

![jump](jump.png)

*In the air.*

### 8. For the game

Write `ice.asm`. Keep the way of the last picture. In each new picture it only goes 3 percent nearer to the way you want. Then you can neither start nor stop quickly. How could you use `Find_Room` and the name of the floor picture, so that only some floors are ice?

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 8: Review

1. How do you find the nearest place on a wall?
2. Why don’t we need a square root there?
3. Which two questions decide whether a body can cross a line?
4. What happens to the part of a way that goes into a wall?
5. Why does `Move_Body` try it three times?
6. Why are there two sums in falling?
7. *Chapter 52:* When is a dot product 0?
8. *Chapter 58:* How does `Find_Room` work?
9. *Chapter 48:* What is gravity in a game?

---

## Part 9: The Programs of This Week

All programs of this chapter lie in the folder `WEEK087`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK087
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | A program with a mistake: you can't climb the stairs. |
| [fixed.asm](fixed.asm) | Solution: Fall_Body sets the feet on each new step. *(solution of an exercise)* |
| [ice.asm](ice.asm) | Solution: the whole map is made of ice. *(solution of an exercise)* |
| [jump.asm](jump.asm) | Solution: the space bar makes the player jump. *(solution of an exercise)* |
| [solid.asm](solid.asm) | You walk, slide, climb and fall. |
| [stand.asm](stand.asm) | Solution: asks for six places if the player can stand there. *(solution of an exercise)* |
| [sticky.asm](sticky.asm) | Solution: without sliding, you stick to every wall. *(solution of an exercise)* |

A program with the 3D engine is built by the script of the engine:

```powershell
PS> ..\engine\build.ps1 broken
PS> .\broken.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK087a.md](WEEK087a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [61-collision.pdf](../textbook/steps/61-collision.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. Find the nearest place on the wall, then compare the distance.
2. Compare squares and save the root.
3. A step may be only so high, and a gap must be high enough.
4. Pushing back from the wall makes you slide.
5. Gravity works in every frame.

---

## Glossary

|               |                                                     |
| ------------- | --------------------------------------------------- |
| **collision** | Two things want to be at the same place.            |
| **to clamp**  | To keep a number between two limits.                |
| **sliding**   | Going on along a wall with what is left of the way. |
| **gravity**   | What makes a fall faster and faster.                |

---

## Additional Resources

- [Slides of this week](WEEK087-SLIDES.pdf)
- [Every step in GDB](WEEK087a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/61-collision.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 86](../WEEK086/WEEK086.md) | [All weeks](../README.md#syllabus) | [Week 88](../WEEK088/WEEK088.md)
