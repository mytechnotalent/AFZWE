# Week 76: Projection: What Is Behind Us, a Cube and the Graphics Card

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

- Explain why far things look small, with one division
- Turn a place on the map into a point on the screen
- Draw a cube and walk around it
- Say what the graphics card gets from you

This week belongs to **Chapter 53: How 3D becomes a flat picture** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the second half of the chapter.

## Review from Week 75

Last week was about *Projection: Why Far Things Are Small*. You should be able to explain these sentences in your own words:

- Divide by the distance, and far things get small
- The eye has three arrows: right, up and forward
- Three dot products move a place into the view of the eye
- The screen is a window into the world

---

## Part 1: What is behind us

What happens with a place **behind** the eye? Its depth is below 0. The division gives a number, and it looks like a real point, but upside down and on the wrong side. And at depth 0 you divide by 0. So before we divide, we must cut.

We put an invisible wall 4 units in front of the eye, the near end. Of every edge, only the part behind this wall is drawn. If one end is too near, `Cut_Near` moves it along the edge until it stands on the wall:

![Figure](img/WEEK076-FIG01.svg)

*The red point is the new end.*

Which part of the way must be cut? Divide what is missing by the whole way, both measured in depth. If 6 units are missing and the whole way is 60, it is one tenth. Then all three numbers move by one tenth of their way. To calculate a place between two others like this is called interpolation, and you will need it many times.

**`engine/view.asm`**

```nasm
.Cut_Near_Compare:
  mov       eax, 1                                              ; expect that all is well
  movss     xmm0, [Near_End]                                    ; load the near end
  subss     xmm0, [rcx+8]                                       ; how much is missing?
  xorps     xmm1, xmm1                                          ; load 0
  comiss    xmm0, xmm1                                          ; is something missing?
  jbe       .Cut_Near_Done                                      ; branch if not
  movss     xmm2, [rdx+8]                                       ; depth of the other end
  comiss    xmm2, [Near_End]                                    ; is it far enough?
  jbe       .Cut_Near_Behind                                    ; branch if not
  subss     xmm2, [rcx+8]                                       ; length of the whole way
  divss     xmm0, xmm2                                          ; which part must be cut?
.Cut_Near_Move:
  movss     xmm1, [rdx]                                         ; right, other end
  subss     xmm1, [rcx]                                         ; the way there
  mulss     xmm1, xmm0                                          ; only this part
  addss     xmm1, [rcx]                                         ; from here
  movss     [rcx], xmm1                                         ; store the new way to the right
  movss     xmm1, [rdx+4]                                       ; top, other end
  subss     xmm1, [rcx+4]                                       ; the way there
  mulss     xmm1, xmm0                                          ; only this part
  addss     xmm1, [rcx+4]                                       ; from here
  movss     [rcx+4], xmm1                                       ; store the new way to the top
  movss     xmm1, [Near_End]                                    ; load the near end
  movss     [rcx+8], xmm1                                       ; store the new depth
  ret                                                           ; return to caller
.Cut_Near_Behind:
```

---

## Part 2: A cube

A body made of lines is just two tables. One holds the corners, the other one says which corners are joined:

**`WEEK076/cube.asm`**

```nasm
Cube_Corners:
  dd        -50.0, -50.0, -50.0                                 ; corner 0, below
  dd        50.0, -50.0, -50.0                                  ; corner 1, below
  dd        50.0, 50.0, -50.0                                   ; corner 2, below
  dd        -50.0, 50.0, -50.0                                  ; corner 3, below
  dd        -50.0, -50.0, 50.0                                  ; corner 4, above
  dd        50.0, -50.0, 50.0                                   ; corner 5, above
  dd        50.0, 50.0, 50.0                                    ; corner 6, above
  dd        -50.0, 50.0, 50.0                                   ; corner 7, above
Cube_Edges:
  db        0, 1, 1, 2, 2, 3, 3, 0                              ; the lower square
  db        4, 5, 5, 6, 6, 7, 7, 4                              ; the upper square
  db        0, 4, 1, 5, 2, 6, 3, 7                              ; four edges between them
```

8 corners, 12 edges. And one function for all bodies of this kind draws them. Look how little is left to do:

**`WEEK076/cube.asm`**

```nasm
Draw_Edges:
.Draw_Edges_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the corners
  mov       r12, rdx                                            ; keep the edges
  mov       r13d, r8d                                           ; keep their number
.Draw_Edges_Next:
  movzx     eax, byte [r12]                                     ; load the first corner
  imul      eax, eax, 12                                        ; 12 bytes for each corner
  movzx     r10d, byte [r12+1]                                  ; load the second corner
  imul      r10d, r10d, 12                                      ; 12 bytes for each corner
  lea       rcx, [rbx+rax]                                      ; address of the first corner
  lea       rdx, [rbx+r10]                                      ; address of the second corner
  mov       r8d, GREEN                                          ; load the color
  call      Draw_Edge                                           ; draw the edge
  add       r12, 2                                              ; go to the next edge
  dec       r13d                                                ; one less to do
  jnz       .Draw_Edges_Next                                    ; repeat for all
.Draw_Edges_Pop_Registers:
```

![cube](cube.png)

![house](house.png)

*A cube, and the house from task 5. Only the tables are different.*

The cube doesn’t move. **The eye** walks around it, always 220 units away, and looks to the middle.

---

## Part 3: And now the card

Your graphics card can do the same calculation, for millions of corners. You only need to tell it the three arrows and the eye. It wants them in a fixed form: a table with 4 rows and 4 numbers in each, called a matrix. A big word for a simple thing: **each row is one dot product.**

| **Row** | **What it calculates**                                       | **From**   |
| ------- | ------------------------------------------------------------ | ---------- |
| 1       | how far to the right                                         | `To_Right` |
| 2       | how far to the top, times 1.6 because the window is wider than high | `To_Top`   |
| 3       | what hides what                                              | `To_Front` |
| 4       | the depth, by which the card divides the others              | `To_Front` |

And why four numbers in a row, if an arrow has three? The place of the eye must be subtracted. But that can be done afterwards, too: (place − eye) · arrow is the same as place · arrow − eye · arrow. The last part is the same for all corners, so it is calculated once. That is the fourth number. `Fill_Row` does exactly this:

**`engine/view.asm`**

```nasm
.Fill_Row_Start:
  movss     xmm0, [rcx]                                         ; load X of the arrow
  movss     [rdx], xmm0                                         ; store it in column 1
  mulss     xmm0, [Eye]                                         ; times X of the eye
  movss     xmm1, [rcx+4]                                       ; load Y of the arrow
  movss     [rdx+16], xmm1                                      ; store it in column 2
  mulss     xmm1, [Eye+4]                                       ; times Y of the eye
  addss     xmm0, xmm1                                          ; add both
  movss     xmm1, [rcx+8]                                       ; load the height of the arrow
  movss     [rdx+32], xmm1                                      ; store it in column 3
  mulss     xmm1, [Eye+8]                                       ; times the height of the eye
  addss     xmm0, xmm1                                          ; add all three
  xorps     xmm0, [Flip_Sign]                                   ; turn the sign
  movss     [rdx+48], xmm0                                      ; store it in column 4
  ret                                                           ; return to caller
```

`Start_View` gives this table to raylib, and `Stop_View` brings the old one back. Between them, **corners are places on the map and no longer pixels.** You will use both from chapter 57 on. Until then we draw lines ourselves, so you see every step.

Row 3 also switches something on: for each pixel, the card remembers how deep the thing there is. A new point is only drawn if it is nearer. This is the depth buffer. So walls may be drawn in any order, and near ones still hide far ones.

---

## Part 4: The code of this lesson

**`engine/view.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Cosine                                                   ; calculates the cosine of an angle
extern DrawLine                                                 ; draws a line
extern rlDisableBackfaceCulling                                 ; draws both sides of a shape
extern rlDisableDepthTest                                       ; draws over everything again
extern rlDrawRenderBatchActive                                  ; draws what is still waiting
extern rlEnableBackfaceCulling                                  ; draws only front sides again
extern rlEnableDepthTest                                        ; lets near things hide far ones
extern rlLoadIdentity                                           ; empties the table
extern rlMatrixMode                                             ; chooses one of the tables
extern rlMultMatrixf                                            ; loads our table
extern rlPopMatrix                                              ; brings the old table back
extern rlPushMatrix                                             ; keeps the table for later
extern Sine                                                     ; calculates the sine of an angle

global Eye                                                      ; where the player looks from
global Eye_Angle                                                ; where the player looks
global Eye_Tilt                                                 ; how far the player looks up
global To_Right                                                 ; arrow to the right of the eye
global To_Top                                                   ; arrow to the top of the eye
global To_Front                                                 ; arrow in front of the eye
global Set_View                                                 ; finds the three arrows of the eye
global To_Eye                                                   ; sees a place from the eye
global To_Screen                                                ; finds the point on the screen
global Draw_Edge                                                ; draws a line between two places
global Start_View                                               ; lets the card draw the view
global Stop_View                                                ; goes back to flat drawing

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Near_End:
  dd        4.0                                                 ; nothing nearer is drawn
Twice_Near:
  dd        8.0                                                 ; two times the near end
Half_Width:
  dd        320.0                                               ; half of WIDTH, also the zoom
Half_Height:
  dd        200.0                                               ; half of HEIGHT
Shape_Of_Window:
  dd        1.6                                                 ; WIDTH divided by HEIGHT
  align     16                                                  ; xorps needs a multiple of 16
Flip_Sign:
  dd        0x80000000, 0, 0, 0                                 ; only the bit of the sign

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Eye:
  resd      3                                                   ; X, Y and height
Eye_Angle:
  resd      1                                                   ; degrees, 0 is east, 90 north
Eye_Tilt:
  resd      1                                                   ; degrees
To_Right:
  resd      3                                                   ; X, Y and height, length 1
To_Top:
  resd      3                                                   ; X, Y and height, length 1
To_Front:
  resd      3                                                   ; X, Y and height, length 1
Turn_Sine:
  resd      1                                                   ; sine of the angle
Turn_Cosine:
  resd      1                                                   ; cosine of the angle
Tilt_Sine:
  resd      1                                                   ; sine of the tilt
Tilt_Cosine:
  resd      1                                                   ; cosine of the tilt
From_Here:
  resd      3                                                   ; one end, seen from the eye
To_There:
  resd      3                                                   ; other end of an edge
Tall:
  resd      3                                                   ; to the top, fit to the window
Table:
  resd      16                                                  ; four rows with four numbers

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Finds the three arrows of the eye.
;
; @details Call it after the eye moved or turned.
;
; @param   None
; @retval  None
;
Set_View:
.Set_View_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  movss     xmm0, [Eye_Angle]                                   ; load the angle
  call      Sine                                                ; its sine
  movss     [Turn_Sine], xmm0                                   ; keep it
  movss     xmm0, [Eye_Angle]                                   ; load the angle
  call      Cosine                                              ; its cosine
  movss     [Turn_Cosine], xmm0                                 ; keep it
  movss     xmm0, [Eye_Tilt]                                    ; load the tilt
  call      Sine                                                ; its sine
  movss     [Tilt_Sine], xmm0                                   ; keep it
  movss     xmm0, [Eye_Tilt]                                    ; load the tilt
  call      Cosine                                              ; its cosine
  movss     [Tilt_Cosine], xmm0                                 ; keep it
  call      Set_Arrows                                          ; make the three arrows
.Set_View_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Makes three arrows from sine and cosine.
;
; @details All are one unit long and stand square on each other.
;
; @param   None
; @retval  None
;
Set_Arrows:
.Set_Arrows_Right:
  movss     xmm2, [Turn_Sine]                                   ; load the sine of the angle
  movss     xmm3, [Turn_Cosine]                                 ; load the cosine of the angle
  movss     [To_Right], xmm2                                    ; X to the right
  movaps    xmm0, xmm3                                          ; copy the cosine
  xorps     xmm0, [Flip_Sign]                                   ; turn its sign
  movss     [To_Right+4], xmm0                                  ; Y to the right
  mov       dword [To_Right+8], 0                               ; the head never leans
.Set_Arrows_Front:
  movaps    xmm0, xmm3                                          ; copy the cosine
  mulss     xmm0, [Tilt_Cosine]                                 ; shorter if the eye looks up
  movss     [To_Front], xmm0                                    ; X to the front
  movaps    xmm0, xmm2                                          ; copy the sine
  mulss     xmm0, [Tilt_Cosine]                                 ; shorter if the eye looks up
  movss     [To_Front+4], xmm0                                  ; Y to the front
  movss     xmm4, [Tilt_Sine]                                   ; load the sine of the tilt
  movss     [To_Front+8], xmm4                                  ; height to the front
.Set_Arrows_Top:
  xorps     xmm4, [Flip_Sign]                                   ; turn the sign
  mulss     xmm3, xmm4                                          ; the head goes back
  movss     [To_Top], xmm3                                      ; X to the top
  mulss     xmm2, xmm4                                          ; the head goes back
  movss     [To_Top+4], xmm2                                    ; Y to the top
  movss     xmm0, [Tilt_Cosine]                                 ; load the cosine of the tilt
  movss     [To_Top+8], xmm0                                    ; height to the top
  ret                                                           ; return to caller

;
; @brief   Sees a place from the eye.
;
; @details Each result is a dot product with one arrow of the eye.
;
; @param   xmm0  X of the place
; @param   xmm1  Y of the place
; @param   xmm2  height of the place
; @retval  xmm0  units to the right, xmm1 to the top, xmm2 to the front
;
To_Eye:
.To_Eye_Way:
  subss     xmm0, [Eye]                                         ; way from the eye, X
  subss     xmm1, [Eye+4]                                       ; way from the eye, Y
  subss     xmm2, [Eye+8]                                       ; way from the eye, height
.To_Eye_Front:
  movss     xmm3, [To_Front]                                    ; X of the arrow
  mulss     xmm3, xmm0                                          ; times X
  movss     xmm4, [To_Front+4]                                  ; Y of the arrow
  mulss     xmm4, xmm1                                          ; times Y
  addss     xmm3, xmm4                                          ; add both
  movss     xmm4, [To_Front+8]                                  ; height of the arrow
  mulss     xmm4, xmm2                                          ; times the height
  addss     xmm3, xmm4                                          ; how far to the front
.To_Eye_Top:
  movss     xmm5, [To_Top]                                      ; X of the arrow
  mulss     xmm5, xmm0                                          ; times X
  movss     xmm4, [To_Top+4]                                    ; Y of the arrow
  mulss     xmm4, xmm1                                          ; times Y
  addss     xmm5, xmm4                                          ; add both
  mulss     xmm2, [To_Top+8]                                    ; height times height
  addss     xmm5, xmm2                                          ; how far to the top
.To_Eye_Right:
  mulss     xmm0, [To_Right]                                    ; X times X
  mulss     xmm1, [To_Right+4]                                  ; Y times Y
  addss     xmm0, xmm1                                          ; how far to the right
  movaps    xmm1, xmm5                                          ; load the second result
  movaps    xmm2, xmm3                                          ; load the third result
  ret                                                           ; return to caller

;
; @brief   Finds the point on the screen.
;
; @details The place must be in front of the eye.
;
; @param   xmm0  units to the right
; @param   xmm1  units to the top
; @param   xmm2  units to the front
; @retval  xmm0  X on the screen, xmm1 Y on the screen
;
To_Screen:
.To_Screen_Start:
  movss     xmm3, [Half_Width]                                  ; load the zoom
  divss     xmm3, xmm2                                          ; far things get small
  mulss     xmm0, xmm3                                          ; way to the right in pixels
  mulss     xmm1, xmm3                                          ; way to the top in pixels
  addss     xmm0, [Half_Width]                                  ; count from the left edge
  movss     xmm4, [Half_Height]                                 ; load the middle
  subss     xmm4, xmm1                                          ; the screen counts down
  movaps    xmm1, xmm4                                          ; load the second result
  ret                                                           ; return to caller

;
; @brief   Draws a line between two places.
;
; @details What lies behind the eye is cut off first.
;
; @param   rcx  address of X, Y and height of one end
; @param   rdx  address of the other end
; @param   r8d  color
; @retval  None
;
Draw_Edge:
.Draw_Edge_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 56                                             ; reserve space on the stack
  mov       rbx, rdx                                            ; keep the second end
  mov       r12d, r8d                                           ; keep the color
  movss     xmm0, [rcx]                                         ; load X
  movss     xmm1, [rcx+4]                                       ; load Y
  movss     xmm2, [rcx+8]                                       ; load the height
  call      To_Eye                                              ; see it from the eye
  movss     [From_Here], xmm0                                   ; keep the way to the right
  movss     [From_Here+4], xmm1                                 ; keep the way to the top
  movss     [From_Here+8], xmm2                                 ; keep the way to the front
  movss     xmm0, [rbx]                                         ; load X
  movss     xmm1, [rbx+4]                                       ; load Y
  movss     xmm2, [rbx+8]                                       ; load the height
  call      To_Eye                                              ; see it from the eye
  movss     [To_There], xmm0                                    ; keep the way to the right
  movss     [To_There+4], xmm1                                  ; keep the way to the top
  movss     [To_There+8], xmm2                                  ; keep the way to the front
  lea       rcx, [From_Here]                                    ; cut this end
  lea       rdx, [To_There]                                     ; on the way to the other one
  call      Cut_Near                                            ; is something in front?
  test      eax, eax                                            ; is the answer no?
  jz        .Draw_Edge_Pop_Registers                            ; branch if all is behind us
  lea       rcx, [To_There]                                     ; cut the other end
  lea       rdx, [From_Here]                                    ; on the way to this one
  call      Cut_Near                                            ; it must be in front now
.Draw_Edge_Screen:
  movss     xmm0, [To_There]                                    ; load the way to the right
  movss     xmm1, [To_There+4]                                  ; load the way to the top
  movss     xmm2, [To_There+8]                                  ; load the way to the front
  call      To_Screen                                           ; find the point
  cvtss2si  r8d, xmm0                                           ; X of the second end
  cvtss2si  r9d, xmm1                                           ; Y of the second end
  movss     xmm0, [From_Here]                                   ; load the way to the right
  movss     xmm1, [From_Here+4]                                 ; load the way to the top
  movss     xmm2, [From_Here+8]                                 ; load the way to the front
  call      To_Screen                                           ; find the point
  cvtss2si  ecx, xmm0                                           ; X of the first end
  cvtss2si  edx, xmm1                                           ; Y of the first end
  mov       [rsp+32], r12d                                      ; the color is place 5
  call      DrawLine                                            ; draw the line
.Draw_Edge_Pop_Registers:
  add       rsp, 56                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Moves an end that is too near to the eye.
;
; @details It goes along the edge until it is far enough.
;
; @param   rcx  address of the end
; @param   rdx  address of the other end
; @retval  eax  0 if both ends are too near
;
Cut_Near:
.Cut_Near_Compare:
  mov       eax, 1                                              ; expect that all is well
  movss     xmm0, [Near_End]                                    ; load the near end
  subss     xmm0, [rcx+8]                                       ; how much is missing?
  xorps     xmm1, xmm1                                          ; load 0
  comiss    xmm0, xmm1                                          ; is something missing?
  jbe       .Cut_Near_Done                                      ; branch if not
  movss     xmm2, [rdx+8]                                       ; depth of the other end
  comiss    xmm2, [Near_End]                                    ; is it far enough?
  jbe       .Cut_Near_Behind                                    ; branch if not
  subss     xmm2, [rcx+8]                                       ; length of the whole way
  divss     xmm0, xmm2                                          ; which part must be cut?
.Cut_Near_Move:
  movss     xmm1, [rdx]                                         ; right, other end
  subss     xmm1, [rcx]                                         ; the way there
  mulss     xmm1, xmm0                                          ; only this part
  addss     xmm1, [rcx]                                         ; from here
  movss     [rcx], xmm1                                         ; store the new way to the right
  movss     xmm1, [rdx+4]                                       ; top, other end
  subss     xmm1, [rcx+4]                                       ; the way there
  mulss     xmm1, xmm0                                          ; only this part
  addss     xmm1, [rcx+4]                                       ; from here
  movss     [rcx+4], xmm1                                       ; store the new way to the top
  movss     xmm1, [Near_End]                                    ; load the near end
  movss     [rcx+8], xmm1                                       ; store the new depth
  ret                                                           ; return to caller
.Cut_Near_Behind:
  xor       eax, eax                                            ; nothing to see
.Cut_Near_Done:
  ret                                                           ; return to caller

;
; @brief   Fills one row of the table.
;
; @details The row does the same as one dot product in To_Eye.
;
; @param   rcx  address of the arrow
; @param   rdx  address of the first number
; @retval  None
;
Fill_Row:
.Fill_Row_Start:
  movss     xmm0, [rcx]                                         ; load X of the arrow
  movss     [rdx], xmm0                                         ; store it in column 1
  mulss     xmm0, [Eye]                                         ; times X of the eye
  movss     xmm1, [rcx+4]                                       ; load Y of the arrow
  movss     [rdx+16], xmm1                                      ; store it in column 2
  mulss     xmm1, [Eye+4]                                       ; times Y of the eye
  addss     xmm0, xmm1                                          ; add both
  movss     xmm1, [rcx+8]                                       ; load the height of the arrow
  movss     [rdx+32], xmm1                                      ; store it in column 3
  mulss     xmm1, [Eye+8]                                       ; times the height of the eye
  addss     xmm0, xmm1                                          ; add all three
  xorps     xmm0, [Flip_Sign]                                   ; turn the sign
  movss     [rdx+48], xmm0                                      ; store it in column 4
  ret                                                           ; return to caller

;
; @brief   Fills all four rows of the table.
;
; @details Row 3 says what hides what, row 4 divides the others.
;
; @param   None
; @retval  None
;
Fill_Table:
.Fill_Table_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  movss     xmm2, [Shape_Of_Window]                             ; the window is wider than high
  movss     xmm0, [To_Top]                                      ; load X of the arrow
  mulss     xmm0, xmm2                                          ; fit it to the window
  movss     [Tall], xmm0                                        ; store it
  movss     xmm0, [To_Top+4]                                    ; load Y of the arrow
  mulss     xmm0, xmm2                                          ; fit it to the window
  movss     [Tall+4], xmm0                                      ; store it
  movss     xmm0, [To_Top+8]                                    ; load the height of the arrow
  mulss     xmm0, xmm2                                          ; fit it to the window
  movss     [Tall+8], xmm0                                      ; store it
  lea       rcx, [To_Right]                                     ; row 1 goes to the right
  lea       rdx, [Table]                                        ; load its address
  call      Fill_Row                                            ; fill it
  lea       rcx, [Tall]                                         ; row 2 goes to the top
  lea       rdx, [Table+4]                                      ; load its address
  call      Fill_Row                                            ; fill it
  lea       rcx, [To_Front]                                     ; row 3 goes to the front
  lea       rdx, [Table+8]                                      ; load its address
  call      Fill_Row                                            ; fill it
  movss     xmm0, [Table+56]                                    ; load the last number of row 3
  subss     xmm0, [Twice_Near]                                  ; the near end gets -1
  movss     [Table+56], xmm0                                    ; store it
  lea       rcx, [To_Front]                                     ; row 4 is the depth itself
  lea       rdx, [Table+12]                                     ; load its address
  call      Fill_Row                                            ; fill it
.Fill_Table_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Lets the card draw the view.
;
; @details From now on, corners are places on the map.
;
; @param   None
; @retval  None
;
Start_View:
.Start_View_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  call      Fill_Table                                          ; calculate the table
  call      rlDrawRenderBatchActive                             ; finish what was drawn before
  mov       ecx, 0x1701                                         ; number of the projection table
  call      rlMatrixMode                                        ; choose it
  call      rlPushMatrix                                        ; keep the old one
  call      rlLoadIdentity                                      ; empty it
  lea       rcx, [Table]                                        ; load address of our table
  call      rlMultMatrixf                                       ; give it to raylib
  mov       ecx, 0x1700                                         ; number of the second table
  call      rlMatrixMode                                        ; choose it
  call      rlLoadIdentity                                      ; it changes nothing
  call      rlEnableDepthTest                                   ; near things hide far ones
  call      rlDisableBackfaceCulling                            ; draw both sides of each shape
.Start_View_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Goes back to flat drawing.
;
; @details From now on, corners are pixels again.
;
; @param   None
; @retval  None
;
Stop_View:
.Stop_View_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  call      rlDrawRenderBatchActive                             ; draw all shapes
  mov       ecx, 0x1701                                         ; number of the projection table
  call      rlMatrixMode                                        ; choose it
  call      rlPopMatrix                                         ; bring the old one back
  mov       ecx, 0x1700                                         ; number of the second table
  call      rlMatrixMode                                        ; choose it
  call      rlLoadIdentity                                      ; it changes nothing
  call      rlDisableDepthTest                                  ; draw over everything again
  call      rlEnableBackfaceCulling                             ; as it was before
.Stop_View_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller
```

The program with the cube:

**`WEEK076/cube.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Close_Screen                                             ; closes the window
extern Cosine                                                   ; calculates the cosine of an angle
extern Draw_Edge                                                ; draws a line between two places
extern Eye                                                      ; where the player looks from
extern Eye_Angle                                                ; where the player looks
extern Eye_Tilt                                                 ; how far the player looks up
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Set_View                                                 ; finds the three arrows of the eye
extern Show_Picture                                             ; shows the finished picture
extern Sine                                                     ; calculates the sine of an angle
extern Step                                                     ; seconds since the last picture

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Cube", 0                                           ; title of the window
Cube_Corners:
  dd        -50.0, -50.0, -50.0                                 ; corner 0, below
  dd        50.0, -50.0, -50.0                                  ; corner 1, below
  dd        50.0, 50.0, -50.0                                   ; corner 2, below
  dd        -50.0, 50.0, -50.0                                  ; corner 3, below
  dd        -50.0, -50.0, 50.0                                  ; corner 4, above
  dd        50.0, -50.0, 50.0                                   ; corner 5, above
  dd        50.0, 50.0, 50.0                                    ; corner 6, above
  dd        -50.0, 50.0, 50.0                                   ; corner 7, above
Cube_Edges:
  db        0, 1, 1, 2, 2, 3, 3, 0                              ; the lower square
  db        4, 5, 5, 6, 6, 7, 7, 4                              ; the upper square
  db        0, 4, 1, 5, 2, 6, 3, 7                              ; four edges between them
Turn_Speed:
  dd        30.0                                                ; degrees in one second
Away:
  dd        -220.0                                              ; the eye is behind the middle
High:
  dd        90.0                                                ; height of the eye
Down:
  dd        -20.0                                               ; it looks down a little

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws a body made of edges.
;
; @details An edge is a pair of numbers, one for each corner.
;
; @param   rcx  address of the corners
; @param   rdx  address of the edges
; @param   r8d  number of edges
; @retval  None
;
Draw_Edges:
.Draw_Edges_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the corners
  mov       r12, rdx                                            ; keep the edges
  mov       r13d, r8d                                           ; keep their number
.Draw_Edges_Next:
  movzx     eax, byte [r12]                                     ; load the first corner
  imul      eax, eax, 12                                        ; 12 bytes for each corner
  movzx     r10d, byte [r12+1]                                  ; load the second corner
  imul      r10d, r10d, 12                                      ; 12 bytes for each corner
  lea       rcx, [rbx+rax]                                      ; address of the first corner
  lea       rdx, [rbx+r10]                                      ; address of the second corner
  mov       r8d, GREEN                                          ; load the color
  call      Draw_Edge                                           ; draw the edge
  add       r12, 2                                              ; go to the next edge
  dec       r13d                                                ; one less to do
  jnz       .Draw_Edges_Next                                    ; repeat for all
.Draw_Edges_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Walks around a cube.
;
; @details The cube never moves. Only the eye does.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 56                                             ; reserve space on the stack
  lea       rcx, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
  mov       eax, [High]                                         ; load the height
  mov       [Eye+8], eax                                        ; the eye is there
  mov       eax, [Down]                                         ; load the tilt
  mov       [Eye_Tilt], eax                                     ; the eye looks down
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  movss     xmm0, [Step]                                        ; load the time of the picture
  mulss     xmm0, [Turn_Speed]                                  ; degrees in this time
  addss     xmm0, [Eye_Angle]                                   ; add the old angle
  movss     [Eye_Angle], xmm0                                   ; store it
  call      Cosine                                              ; its cosine
  mulss     xmm0, [Away]                                        ; so far from the middle
  movss     [Eye], xmm0                                         ; X of the eye
  movss     xmm0, [Eye_Angle]                                   ; load the angle
  call      Sine                                                ; its sine
  mulss     xmm0, [Away]                                        ; so far from the middle
  movss     [Eye+4], xmm0                                       ; Y of the eye
  call      Set_View                                            ; make the three arrows
  lea       rcx, [Cube_Corners]                                 ; load the corners
  lea       rdx, [Cube_Edges]                                   ; load the edges
  mov       r8d, 12                                             ; load the number of edges
  call      Draw_Edges                                          ; draw them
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

> **Try it**
>
> 1. Change `Half_Width` to 640. What happens to the cube? What does a photographer call that?
> 2. Let the eye look down by 60 degrees. What must you do so that the cube stays in the middle?
> 3. Remove one pair of numbers from the edges. What else must you change?

---

## Part 5: Common mistakes

- **`Set_View` is forgotten.** The eye moves, but its arrows still show in the old direction.
- **The middle is not added.** Everything lies around the upper left corner.
- **Nothing is cut.** As soon as you walk past a corner, lines shoot across the whole window.
- **X and depth are swapped.** The picture is a mirror picture or turned by 90 degrees. Test with one single point first.
- **The number of edges is wrong.** Too few: lines are missing. Too many: the function reads what comes behind the table.

See every line of the programs of this chapter at work in [WEEK076a.md](WEEK076a.md).

---

## Part 6: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. On paper

The eye stands at (0, 0, 0) and looks to the east. Where on the screen are these places? One of them can’t be seen at all.

| ****Place****   | ****Right**** | ****Top**** | ****Front**** | ****X**** | ****Y**** |
| --------------- | ------------- | ----------- | ------------- | --------- | --------- |
| (320, 0, 0)     |               |             |               |           |           |
| (100, 50, 0)    |               |             |               |           |           |
| (200, −100, 50) |               |             |               |           |           |
| (−50, 10, 0)    |               |             |               |           |           |

### 2. How large?

A door is 128 units high. How many pixels high is it at a depth of 128? And at 256? And at 1024? At which depth is it only one pixel high?

### 3. Put it in order

A corner of a wall goes to the screen. Number the steps from 1 to 6.

\_\_\_\_\_\_\_\_ divide by the depth

\_\_\_\_\_\_\_\_ subtract the eye

\_\_\_\_\_\_\_\_ add the middle of the window

\_\_\_\_\_\_\_\_ three dot products

\_\_\_\_\_\_\_\_ cut off what is too near

\_\_\_\_\_\_\_\_ multiply by the zoom

### 4. Be the repair shop

In `broken.asm` the cube should stay in the middle, as in `cube.asm`. But it flies out of the window. Which line is in the wrong place?

![broken](broken.png)

*After two seconds the cube is nearly gone.*

### 5. A house

Make `house.asm` out of the cube: two more corners for the roof at (−50, 0, 90) and (50, 0, 90), and five more edges. Draw it on paper first and write a number at each corner.

### 6. The floor

Write `floor.asm`: 21 lines to the north and 21 lines to the east, 100 units apart, at the height 0. The eye is 60 units high. Where on the screen is the horizon? Why exactly there?

![floor](floor.png)

*Lines that never meet, and yet they do.*

### 7. Your own body

Invent the tables for a pyramid, a table with four legs, or the letter F. Use `Draw_Edges` without changing it.

### 8. For the game

Write `fly.asm`: the floor from task 6 with the cube on it. The arrow keys to the left and right turn the eye, the arrow key up flies in the direction of `To_Front`. Add two more keys that tilt the eye. Now you can fly up and down, too, because `To_Front` has a third number. This is the “Booth Mode” of FighterVex, the one that flies through walls.

![fly](fly.png)

*Flying around the cube.*

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 7: Review

1. What happens to the size if something is three times as far away?
2. Which three numbers do we need for each place, seen from the eye?
3. Which calculation gives them?
4. Why are the arrows of the eye only calculated once for each picture?
5. Why must things too near to the eye be cut off?
6. What does one row of the matrix do?
7. What does the depth buffer keep for each pixel?
8. *Chapter 52:* How do you get the way from the eye to a place?
9. *Chapter 43:* What does `cvtss2si` do?
10. *Chapter 36:* How large is a table with 8 corners and three floats each?

---

## Part 8: The Programs of This Week

All programs of this chapter lie in the folder `WEEK076`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK076
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | A program with a mistake: the cube flies out of the window. |
| [cube.asm](cube.asm) | A cube, seen from an eye that walks around it. |
| [fixed.asm](fixed.asm) | Solution: new arrows for each picture. *(solution of an exercise)* |
| [floor.asm](floor.asm) | Solution: a floor made of lines. *(solution of an exercise)* |
| [fly.asm](fly.asm) | Solution: flies over the floor and around the cube. *(solution of an exercise)* |
| [house.asm](house.asm) | Solution: a house made of 10 corners and 17 edges. |
| [points.asm](points.asm) | Shows how far things get small on the screen. |

A program with the 3D engine is built by the script of the engine:

```powershell
PS> ..\engine\build.ps1 broken
PS> .\broken.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK076a.md](WEEK076a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [53-projection.pdf](../textbook/steps/53-projection.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. Things behind the eye must be cut away.
2. Never divide by a distance of zero.
3. A cube is eight corners and twelve edges.
4. The card gets triangles and one matrix.

---

## Glossary

|                     |                                                              |
| ------------------- | ------------------------------------------------------------ |
| **projection**      | Turns places in space into points on a flat screen.          |
| **depth**           | How far something is in front of the eye.                    |
| **vanishing point** | The point where all far things come together.                |
| **interpolation**   | Calculating a value between two others.                      |
| **matrix**          | A table of numbers. Each row is a dot product.               |
| **depth buffer**    | Keeps the depth of each pixel, so near things hide far ones. |

---

## Additional Resources

- [Slides of this week](WEEK076-SLIDES.pdf)
- [Every step in GDB](WEEK076a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/53-projection.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 75](../WEEK075/WEEK075.md) | [All weeks](../README.md#syllabus) | [Week 77](../WEEK077/WEEK077.md)
