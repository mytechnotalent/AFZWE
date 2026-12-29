# Week 82: Walls: Three Pieces and Doors That Need No Code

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

- Say what the graphics card wants to know about a corner
- Lay a picture on a wall, once or a hundred times
- Cut a line of the map into its three pieces
- Open a door by changing one single number

This week belongs to **Chapter 57: Walls** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the second half of the chapter.

## Review from Week 81

Last week was about *Walls: Corners, Triangles and Laying a Texture*. You should be able to explain these sentences in your own words:

- A wall is two triangles
- A corner has a place, a place in the picture and a light
- u goes along the wall, v goes down
- The length of the wall says how often the picture repeats

---

## Part 1: Three pieces

Now look at a line with two sides. Behind it is another room, with its own floor and its own ceiling:

![Figure](img/WEEK082-FIG01.svg)

*One line can show up to three pieces of wall.*

- The **upper** piece is there if the ceiling behind is lower. You see it above a door.
- The **lower** piece is there if the floor behind is higher. **It is the front of a step.**
- The **middle** is open. Only a grate or a fence hangs there.

A line with only one side is easier: one piece from the floor to the ceiling.

Each side has three names of pictures, one for each piece. In the editor they are called *upper*, *middle* and *lower*. Now you know why.

We don’t have to ask whether a piece exists. `Draw_Piece` compares top and bottom. If nothing is left, it draws nothing:

**`engine/wall.asm`**

```nasm
Draw_Piece:
.Draw_Piece_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       r12d, ecx                                           ; keep the number
  movss     xmm0, [Top]                                         ; load the upper end
  comiss    xmm0, [Bottom]                                      ; compare with the lower end
  jbe       .Draw_Piece_Pop_Registers                           ; branch if nothing is left
```

So the same three calls work for every line of every map: for steps, windows, doors and lifts.

---

## Part 2: Why doors need no code here

Look at `Draw_Upper`. The piece begins at the ceiling **behind** and ends at our own ceiling. It reads both heights from the sectors, **in every picture anew**.

A closed door is a room whose ceiling lies on the floor. The upper piece is then as high as the whole door, and there you see its picture. Now lift the ceiling of this room by 1 unit in each picture. The piece gets smaller and smaller, and the opening larger and larger. The door opens! No line in `wall.asm` knows the word “door”.

But there is one detail. If the picture hung from our ceiling, it would stay where it is while the door goes up, like a curtain that is cut off at the bottom. It should go up **with** the door. So the hook of the upper piece is calculated from below, from the edge that moves:

**`engine/wall.asm`**

```nasm
  movss     [Hook], xmm2                                        ; expect it to hang from there
  test      dword [rbx+Line.flags], LINE_TOP_FREE               ; is that right?
  jnz       .Draw_Upper_Shift                                   ; branch if it is
  mov       ecx, [r12+Side.upper]                               ; load the picture
  call      High                                                ; how high is it?
  addss     xmm0, [Bottom]                                      ; this much above the opening
  movss     [Hook], xmm0                                        ; so a door takes its picture along
.Draw_Upper_Shift:
```

If a wall shouldn’t move along, the map says so with a flag, “upper unpegged” in the editor. That is `LINE_TOP_FREE`.

![door](door.png)

*The door is half open. One number has changed, nothing else.*

---

## Part 3: All of them

`Draw_Walls` goes through all lines and draws the right side. If there is a left side, it draws that one, too, with both ends swapped, because from behind, left is right.

![walls](walls.png)

*The hall. Between the walls you look into nothing, because floors are still missing.*

Are the walls drawn in the right order, from far to near? No! We don’t care about it. The depth buffer keeps for each pixel how near the nearest wall is.

> **Look deeper**
>
> In 1993 there was no such buffer. Doom drew walls from near to far and never painted a pixel twice. For this it had to know the order, and it found it with the BSP tree of the next chapter. We need this tree only for the floors.

---

## Part 4: The code of this lesson

**`engine/wall.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Length                                                   ; measures the length of an arrow
extern Line_List                                                ; all lines of the map
extern Pictures                                                 ; table with all pictures
extern rlBegin                                                  ; begins to take corners
extern rlColor4ub                                               ; takes the color of a corner
extern rlEnd                                                    ; ends the shape
extern rlSetTexture                                             ; chooses the picture
extern rlTexCoord2f                                             ; takes the place in the picture
extern rlVertex3f                                               ; takes the place of a corner

global Corners                                                  ; corners of the shape to draw
global Draw_Shape                                               ; draws the shape in Corners
global Draw_Walls                                               ; draws all walls of the map

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Corners:
  resb      MOST_CORNERS*Corner_size                            ; room for one shape
From_X:
  resd      1                                                   ; left end of the wall, X
From_Y:
  resd      1                                                   ; left end of the wall, Y
To_X:
  resd      1                                                   ; right end of the wall, X
To_Y:
  resd      1                                                   ; right end of the wall, Y
Start_U:
  resd      1                                                   ; first column of the picture
Wall_Length:
  resd      1                                                   ; length of the wall
Shine:
  resd      1                                                   ; light of the wall
Bottom:
  resd      1                                                   ; lower end of the piece
Top:
  resd      1                                                   ; upper end of the piece
Hook:
  resd      1                                                   ; height where the picture begins

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Sends one corner to the card.
;
; @details First its place in the picture, then its place on the map.
;
; @param   rcx  address of the corner
; @retval  None
;
Put_Corner:
.Put_Corner_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the corner
  movss     xmm0, [rbx+Corner.u]                                ; load the place across
  movss     xmm1, [rbx+Corner.v]                                ; load the place down
  call      rlTexCoord2f                                        ; say it
  movss     xmm0, [rbx+Corner.x]                                ; load X
  movss     xmm1, [rbx+Corner.y]                                ; load Y
  movss     xmm2, [rbx+Corner.z]                                ; load the height
  call      rlVertex3f                                          ; now the corner is complete
.Put_Corner_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Draws the shape in Corners.
;
; @details It is cut into pieces with four corners, like a fan.
;
; @param   ecx  number of the picture
; @param   edx  number of corners
; @param   r8d  light from 0 to 255
; @retval  None
;
Draw_Shape:
.Draw_Shape_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  test      ecx, ecx                                            ; is there a picture?
  jz        .Draw_Shape_Pop_Registers                           ; branch if not
  mov       r12d, edx                                           ; keep the number of corners
  mov       r13d, r8d                                           ; keep the light
  shl       ecx, 5                                              ; 32 bytes for each picture
  lea       rbx, [Pictures]                                     ; load address of the table
  mov       ecx, [rbx+rcx+Picture.card]                         ; load the number of the card
  call      rlSetTexture                                        ; use this picture
  mov       ecx, 7                                              ; pieces with four corners
  call      rlBegin                                             ; begin
  mov       ecx, r13d                                           ; red
  mov       edx, r13d                                           ; green
  mov       r8d, r13d                                           ; blue
  mov       r9d, 255                                            ; not clear
  call      rlColor4ub                                          ; all corners get this color
  mov       ebx, 1                                              ; begin with corner 1
  dec       r12d                                                ; number of the last corner
.Draw_Shape_Next:
  cmp       ebx, r12d                                           ; is there a piece left?
  jae       .Draw_Shape_End                                     ; branch if not
  lea       rcx, [Corners]                                      ; every piece begins at corner 0
  call      Put_Corner                                          ; send it
  mov       ecx, ebx                                            ; load the next number
  call      Put_Number                                          ; send this corner
  lea       ecx, [rbx+1]                                        ; load the next number
  call      Put_Number                                          ; send this corner
  lea       ecx, [rbx+2]                                        ; load the next number
  cmp       ecx, r12d                                           ; is there such a corner?
  cmova     ecx, r12d                                           ; if not, take the last one twice
  call      Put_Number                                          ; send this corner
  add       ebx, 2                                              ; go on with the next piece
  jmp       .Draw_Shape_Next                                    ; repeat
.Draw_Shape_End:
  call      rlEnd                                               ; the shape is complete
.Draw_Shape_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Sends a corner by its number.
;
; @details It calculates the address and goes on in Put_Corner.
;
; @param   ecx  number
; @retval  None
;
Put_Number:
.Put_Number_Start:
  imul      ecx, ecx, Corner_size                               ; bytes before this corner
  lea       r10, [Corners]                                      ; load address of the first one
  add       rcx, r10                                            ; address of this one
  jmp       Put_Corner                                          ; its ret goes to our caller

;
; @brief   Fills in one corner of a wall.
;
; @details Rows of the picture count down from the hook.
;
; @param   rcx  address of the corner
; @param   rdx  address of X and Y
; @param   r8  address of the picture
; @param   xmm4  height
; @param   xmm5  place across
; @retval  None
;
Set_Corner:
.Set_Corner_Start:
  mov       rax, [rdx]                                          ; load X and Y at once
  mov       [rcx+Corner.x], rax                                 ; store both
  movss     [rcx+Corner.z], xmm4                                ; store the height
  movss     xmm0, [Hook]                                        ; load the start of the picture
  subss     xmm0, xmm4                                          ; how many rows below it?
  cvtsi2ss  xmm1, dword [r8+Picture.height]                     ; load the height of the picture
  divss     xmm0, xmm1                                          ; as a part of the picture
  movss     [rcx+Corner.v], xmm0                                ; store the place down
  cvtsi2ss  xmm1, dword [r8+Picture.width]                      ; load the width of the picture
  divss     xmm5, xmm1                                          ; as a part of the picture
  movss     [rcx+Corner.u], xmm5                                ; store the place across
  ret                                                           ; return to caller

;
; @brief   Draws one piece of a wall.
;
; @details Its place is in Bottom, Top and Hook.
;
; @param   ecx  number of the picture
; @retval  None
;
Draw_Piece:
.Draw_Piece_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       r12d, ecx                                           ; keep the number
  movss     xmm0, [Top]                                         ; load the upper end
  comiss    xmm0, [Bottom]                                      ; compare with the lower end
  jbe       .Draw_Piece_Pop_Registers                           ; branch if nothing is left
  mov       ebx, r12d                                           ; copy the number
  shl       rbx, 5                                              ; 32 bytes for each picture
  lea       r10, [Pictures]                                     ; load address of the table
  add       rbx, r10                                            ; address of this picture
  lea       rcx, [Corners]                                      ; corner 0 is at the bottom left
  lea       rdx, [From_X]                                       ; the left end
  mov       r8, rbx                                             ; load the picture
  movss     xmm4, [Bottom]                                      ; load the height
  movss     xmm5, [Start_U]                                     ; load the place across
  call      Set_Corner                                          ; fill it in
  lea       rcx, [Corners+Corner_size]                          ; corner 1 is at the top left
  lea       rdx, [From_X]                                       ; the left end
  mov       r8, rbx                                             ; load the picture
  movss     xmm4, [Top]                                         ; load the height
  movss     xmm5, [Start_U]                                     ; load the place across
  call      Set_Corner                                          ; fill it in
  lea       rcx, [Corners+Corner_size*2]                        ; corner 2 is at the top right
  lea       rdx, [To_X]                                         ; the right end
  mov       r8, rbx                                             ; load the picture
  movss     xmm4, [Top]                                         ; load the height
  movss     xmm5, [Start_U]                                     ; load the place across
  addss     xmm5, [Wall_Length]                                 ; the whole wall further
  call      Set_Corner                                          ; fill it in
  lea       rcx, [Corners+Corner_size*3]                        ; corner 3 is at the bottom right
  lea       rdx, [To_X]                                         ; the right end
  mov       r8, rbx                                             ; load the picture
  movss     xmm4, [Bottom]                                      ; load the height
  movss     xmm5, [Start_U]                                     ; load the place across
  addss     xmm5, [Wall_Length]                                 ; the whole wall further
  call      Set_Corner                                          ; fill it in
  mov       ecx, r12d                                           ; load the number of the picture
  mov       edx, 4                                              ; four corners
  mov       r8d, [Shine]                                        ; load the light
  call      Draw_Shape                                          ; draw it
.Draw_Piece_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Gives the height of a picture.
;
; @details It is the same in points and in units of the map.
;
; @param   ecx  number of the picture
; @retval  xmm0  height
;
High:
.High_Start:
  shl       ecx, 5                                              ; 32 bytes for each picture
  lea       r10, [Pictures]                                     ; load address of the table
  cvtsi2ss  xmm0, dword [r10+rcx+Picture.height]                ; make it a float
  ret                                                           ; return to caller

;
; @brief   Draws a wall without an opening.
;
; @details It goes from the floor to the ceiling.
;
; @param   rcx  address of the line
; @param   rdx  address of the side
; @retval  None
;
Draw_Closed:
.Draw_Closed_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the line
  mov       r12, rdx                                            ; keep the side
  mov       r10, [r12+Side.sector]                              ; load the room
  movss     xmm1, [r10+Sector.floor]                            ; load the floor
  movss     [Bottom], xmm1                                      ; the piece begins there
  movss     xmm2, [r10+Sector.ceiling]                          ; load the ceiling
  movss     [Top], xmm2                                         ; the piece ends there
  movss     [Hook], xmm2                                        ; it hangs from the ceiling
  test      dword [rbx+Line.flags], LINE_LOW_FREE               ; should it stand on the floor?
  jz        .Draw_Closed_Shift                                  ; branch if not
  mov       ecx, [r12+Side.middle]                              ; load the picture
  call      High                                                ; how high is it?
  addss     xmm0, [Bottom]                                      ; this much above the floor
  movss     [Hook], xmm0                                        ; it begins there
.Draw_Closed_Shift:
  movss     xmm0, [Hook]                                        ; load the start of the picture
  addss     xmm0, [r12+Side.y]                                  ; move it as the map says
  movss     [Hook], xmm0                                        ; store it
  mov       ecx, [r12+Side.middle]                              ; load the picture
  call      Draw_Piece                                          ; draw it
.Draw_Closed_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Draws the piece above an opening.
;
; @details The room behind has a lower ceiling.
;
; @param   rcx  address of the line
; @param   rdx  address of the side
; @param   r8  address of the room behind
; @retval  None
;
Draw_Upper:
.Draw_Upper_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the line
  mov       r12, rdx                                            ; keep the side
  movss     xmm1, [r8+Sector.ceiling]                           ; load the ceiling behind
  movss     [Bottom], xmm1                                      ; the piece begins there
  mov       r10, [r12+Side.sector]                              ; load our room
  movss     xmm2, [r10+Sector.ceiling]                          ; load our ceiling
  movss     [Top], xmm2                                         ; the piece ends there
  movss     [Hook], xmm2                                        ; expect it to hang from there
  test      dword [rbx+Line.flags], LINE_TOP_FREE               ; is that right?
  jnz       .Draw_Upper_Shift                                   ; branch if it is
  mov       ecx, [r12+Side.upper]                               ; load the picture
  call      High                                                ; how high is it?
  addss     xmm0, [Bottom]                                      ; this much above the opening
  movss     [Hook], xmm0                                        ; so a door takes its picture along
.Draw_Upper_Shift:
  movss     xmm0, [Hook]                                        ; load the start of the picture
  addss     xmm0, [r12+Side.y]                                  ; move it as the map says
  movss     [Hook], xmm0                                        ; store it
  mov       ecx, [r12+Side.upper]                               ; load the picture
  call      Draw_Piece                                          ; draw it
.Draw_Upper_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Draws the piece below an opening.
;
; @details It is the front of a step.
;
; @param   rcx  address of the line
; @param   rdx  address of the side
; @param   r8  address of the room behind
; @retval  None
;
Draw_Lower:
.Draw_Lower_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       r10, [rdx+Side.sector]                              ; load our room
  movss     xmm1, [r10+Sector.floor]                            ; load our floor
  movss     [Bottom], xmm1                                      ; the piece begins there
  movss     xmm2, [r8+Sector.floor]                             ; load the floor behind
  movss     [Top], xmm2                                         ; the piece ends there
  test      dword [rcx+Line.flags], LINE_LOW_FREE               ; does the picture stay in place?
  jz        .Draw_Lower_Shift                                   ; branch if not
  movss     xmm2, [r10+Sector.ceiling]                          ; then it hangs from our ceiling
.Draw_Lower_Shift:
  addss     xmm2, [rdx+Side.y]                                  ; move it as the map says
  movss     [Hook], xmm2                                        ; the picture begins there
  mov       ecx, [rdx+Side.lower]                               ; load the picture
  call      Draw_Piece                                          ; draw it
.Draw_Lower_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Draws a picture in an opening, such as a grate.
;
; @details It never repeats from top to bottom.
;
; @param   rcx  address of the line
; @param   rdx  address of the side
; @param   r8  address of the room behind
; @retval  None
;
Draw_Middle:
.Draw_Middle_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  cmp       dword [rdx+Side.middle], 0                          ; is there a picture?
  je        .Draw_Middle_Pop_Registers                          ; branch if not
  mov       rbx, rdx                                            ; keep the side
  mov       r10, [rbx+Side.sector]                              ; load our room
  movss     xmm1, [r10+Sector.floor]                            ; load our floor
  maxss     xmm1, [r8+Sector.floor]                             ; the higher floor counts
  movss     xmm2, [r10+Sector.ceiling]                          ; load our ceiling
  minss     xmm2, [r8+Sector.ceiling]                           ; the lower ceiling counts
  movaps    xmm3, xmm2                                          ; it hangs from the top
  addss     xmm3, [rbx+Side.y]                                  ; move it as the map says
  movss     [Hook], xmm3                                        ; the picture begins there
  minss     xmm2, xmm3                                          ; no higher than the picture
  movss     [Top], xmm2                                         ; store the upper end
  mov       ecx, [rbx+Side.middle]                              ; load the picture
  call      High                                                ; how high is it?
  subss     xmm3, xmm0                                          ; the lower end of the picture
  maxss     xmm1, xmm3                                          ; no lower than the picture
  movss     [Bottom], xmm1                                      ; store the lower end
  mov       ecx, [rbx+Side.middle]                              ; load the picture
  call      Draw_Piece                                          ; draw it
.Draw_Middle_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Draws what one side of a line shows.
;
; @details Both ends of the wall must be in From_X to To_Y.
;
; @param   rcx  address of the line
; @param   rdx  address of the side
; @param   r8  address of the other side, or 0
; @retval  None
;
Draw_Side:
.Draw_Side_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the line
  mov       r12, rdx                                            ; keep the side
  mov       r13, r8                                             ; keep the other side
  mov       eax, [r12+Side.x]                                   ; load how far the picture moves
  mov       [Start_U], eax                                      ; the wall begins there
  mov       r10, [r12+Side.sector]                              ; load the room
  mov       eax, [r10+Sector.light]                             ; load its light
  mov       [Shine], eax                                        ; all pieces get it
  movss     xmm0, [To_X]                                        ; load the right end
  subss     xmm0, [From_X]                                      ; way from the left end, X
  movss     xmm1, [To_Y]                                        ; load the right end
  subss     xmm1, [From_Y]                                      ; way from the left end, Y
  call      Length                                              ; how long is the wall?
  movss     [Wall_Length], xmm0                                 ; keep it
  test      r13, r13                                            ; is there a room behind?
  jnz       .Draw_Side_Open                                     ; branch if there is
  mov       rcx, rbx                                            ; load the line
  mov       rdx, r12                                            ; load the side
  call      Draw_Closed                                         ; draw the whole wall
  jmp       .Draw_Side_Pop_Registers                            ; done
.Draw_Side_Open:
  mov       r13, [r13+Side.sector]                              ; load the room behind
  mov       rcx, rbx                                            ; load the line
  mov       rdx, r12                                            ; load the side
  mov       r8, r13                                             ; load the room behind
  call      Draw_Upper                                          ; draw what is above
  mov       rcx, rbx                                            ; load the line
  mov       rdx, r12                                            ; load the side
  mov       r8, r13                                             ; load the room behind
  call      Draw_Lower                                          ; draw what is below
  mov       rcx, rbx                                            ; load the line
  mov       rdx, r12                                            ; load the side
  mov       r8, r13                                             ; load the room behind
  call      Draw_Middle                                         ; draw what is between them
.Draw_Side_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Draws all walls of the map.
;
; @details Every line shows its right side, and its left side if it has one.
;
; @param   None
; @retval  None
;
Draw_Walls:
.Draw_Walls_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, [Line_List+List.items]                         ; begin with the first line
  mov       r12d, [Line_List+List.count]                        ; load the number of lines
.Draw_Walls_Next:
  mov       rax, [rbx+Line.x1]                                  ; load the start
  mov       [From_X], rax                                       ; from the right side it is left
  mov       rax, [rbx+Line.x2]                                  ; load the end
  mov       [To_X], rax                                         ; from the right side it is right
  mov       rcx, rbx                                            ; load the line
  mov       rdx, [rbx+Line.front]                               ; load the right side
  mov       r8, [rbx+Line.back]                                 ; load the other one
  call      Draw_Side                                           ; draw it
  mov       rdx, [rbx+Line.back]                                ; load the left side
  test      rdx, rdx                                            ; is there one?
  jz        .Draw_Walls_Skip                                    ; branch if not
  mov       rax, [rbx+Line.x2]                                  ; now all is the other way round
  mov       [From_X], rax                                       ; the end is left
  mov       rax, [rbx+Line.x1]                                  ; load the start
  mov       [To_X], rax                                         ; the start is right
  mov       rcx, rbx                                            ; load the line
  mov       r8, [rbx+Line.front]                                ; load the other side
  call      Draw_Side                                           ; draw it
.Draw_Walls_Skip:
  add       rbx, Line_size                                      ; go to the next line
  dec       r12d                                                ; one less to do
  jnz       .Draw_Walls_Next                                    ; repeat for all
.Draw_Walls_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller
```

One wall made of data:

**`WEEK082/one.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern Corners                                                  ; corners of the shape to draw
extern Draw_Shape                                               ; draws the shape in Corners
extern Eye                                                      ; where the player looks from
extern Get_Wall                                                 ; gets a picture for walls
extern Load_Colors                                              ; loads the 256 colors of the game
extern memcpy                                                   ; copies bytes
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Set_View                                                 ; finds the three arrows of the eye
extern Show_Picture                                             ; shows the finished picture
extern Start_View                                               ; lets the card draw the view
extern Stop_View                                                ; goes back to flat drawing

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "One wall", 0                                       ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
  align     8                                                   ; begin at a multiple of 8
Wanted:
  dq        "OSPRTA40"                                          ; name of the picture
My_Wall:
  dd        -100.0, 150.0, 0.0, 0.0, 1.0                        ; corner 0, at the bottom left
  dd        -100.0, 150.0, 128.0, 0.0, 0.0                      ; corner 1, at the top left
  dd        150.0, 150.0, 128.0, 1.0, 0.0                       ; corner 2, at the top right
  dd        150.0, 150.0, 0.0, 1.0, 1.0                         ; corner 3, at the bottom right
Start_Eye:
  dd        0.0, 0.0, 64.0                                      ; X, Y and height
  dd        70.0                                                ; degrees where it looks

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws a single wall.
;
; @details Each corner knows its place on the map and in the picture.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 48                                             ; reserve space on the stack
  lea       rcx, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
  lea       rcx, [File_Base]                                    ; load the name of the file
  call      Add_Wad                                             ; colors, things and sounds
  lea       rcx, [File_Pictures]                                ; load the name of the file
  call      Add_Wad                                             ; pictures for walls and floors
  call      Load_Colors                                         ; load the colors
  mov       rcx, [Wanted]                                       ; load the name of the picture
  call      Get_Wall                                            ; get it
  mov       ebx, eax                                            ; keep its number
  movups    xmm0, [Start_Eye]                                   ; load all four numbers
  movups    [Eye], xmm0                                         ; the angle lies behind the height
  call      Set_View                                            ; make the three arrows
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  call      Start_View                                          ; now corners are places on the map
  lea       rcx, [Corners]                                      ; load address of the shape
  lea       rdx, [My_Wall]                                      ; load address of our wall
  mov       r8d, 4*Corner_size                                  ; load the number of bytes
  call      memcpy                                              ; copy all four corners
  mov       ecx, ebx                                            ; load the number of the picture
  mov       edx, 4                                              ; four corners
  mov       r8d, 255                                            ; full light
  call      Draw_Shape                                          ; draw the wall
  call      Stop_View                                           ; now corners are pixels again
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 48                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

And the whole map:

**`WEEK082/walls.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern Draw_Walls                                               ; draws all walls of the map
extern Eye                                                      ; where the player looks from
extern Eye_Angle                                                ; where the player looks
extern IsKeyDown                                                ; asks if a key is held down
extern Load_Colors                                              ; loads the 256 colors of the game
extern Load_Map                                                 ; loads all lists of a map
extern Load_Pictures                                            ; loads all pictures of the map
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Set_View                                                 ; finds the three arrows of the eye
extern Show_Picture                                             ; shows the finished picture
extern Start_View                                               ; lets the card draw the view
extern Step                                                     ; seconds since the last picture
extern Stop_View                                                ; goes back to flat drawing
extern To_Front                                                 ; arrow in front of the eye

global main                                                     ; let the linker see main

KEY_RIGHT                     equ 262                           ; number of the key
KEY_LEFT                      equ 263                           ; number of the key
KEY_UP                        equ 265                           ; number of the key

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Walls", 0                                          ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
File_Map:
  db        "../wads/book.wad", 0                               ; our map
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
Start_Eye:
  dd        600.0, 60.0, 56.0                                   ; X, Y and height
  dd        35.0                                                ; degrees where it looks
Turn_Speed:
  dd        90.0                                                ; degrees in one second
Fly_Speed:
  dd        200.0                                               ; units in one second

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Flies through a map with walls.
;
; @details There are no floors yet. That is the next chapter.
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
  call      Load_Pictures                                       ; load the pictures
  movups    xmm0, [Start_Eye]                                   ; load all four numbers
  movups    [Eye], xmm0                                         ; the angle lies behind the height
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  mov       ecx, KEY_LEFT                                       ; load the key
  call      IsKeyDown                                           ; is it held?
  test      al, al                                              ; is the answer no?
  jz        .main_Right                                         ; branch if it is
  movss     xmm0, [Turn_Speed]                                  ; degrees in one second
  mulss     xmm0, [Step]                                        ; degrees in this picture
  movss     xmm1, [Eye_Angle]                                   ; load the angle
  addss     xmm1, xmm0                                          ; turn to the left
  movss     [Eye_Angle], xmm1                                   ; store it
.main_Right:
  mov       ecx, KEY_RIGHT                                      ; load the key
  call      IsKeyDown                                           ; is it held?
  test      al, al                                              ; is the answer no?
  jz        .main_Fly                                           ; branch if it is
  movss     xmm0, [Turn_Speed]                                  ; degrees in one second
  mulss     xmm0, [Step]                                        ; degrees in this picture
  movss     xmm1, [Eye_Angle]                                   ; load the angle
  subss     xmm1, xmm0                                          ; turn to the right
  movss     [Eye_Angle], xmm1                                   ; store it
.main_Fly:
  mov       ecx, KEY_UP                                         ; load the key
  call      IsKeyDown                                           ; is it held?
  test      al, al                                              ; is the answer no?
  jz        .main_World                                         ; branch if it is
  movss     xmm2, [Fly_Speed]                                   ; units in one second
  mulss     xmm2, [Step]                                        ; units in this picture
  movss     xmm0, [To_Front]                                    ; X of the arrow
  mulss     xmm0, xmm2                                          ; as long as one step
  addss     xmm0, [Eye]                                         ; add the old place
  movss     [Eye], xmm0                                         ; store it
  movss     xmm0, [To_Front+4]                                  ; Y of the arrow
  mulss     xmm0, xmm2                                          ; as long as one step
  addss     xmm0, [Eye+4]                                       ; add the old place
  movss     [Eye+4], xmm0                                       ; store it
.main_World:
  call      Set_View                                            ; make the three arrows
  call      Start_View                                          ; now corners are places on the map
  call      Draw_Walls                                          ; draw all walls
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

> **Try it**
>
> 1. Give the wall in `one.asm` a `u` from 0 to 0.5. Were you right?
> 2. Move only the two upper corners of `My_Wall` 50 units to the north. What do you get?
> 3. Fly out of the map in `walls.asm`, through a wall. What do you see from behind, and why?

---

## Part 5: Common mistakes

- **The picture is upside down.** `v` is 0 at the **top**.
- **The picture is stretched.** `u` was divided by the height of the picture and not by its width.
- **`Start_View` is missing.** Then the card takes the places on the map for pixels, and you see one huge colored area or nothing.
- **`Load_Pictures` before `Load_Map`.** Then there are no sides yet that could get a picture.
- **The picture 0.** It means “no picture”. `Draw_Shape` must go home at once.

See every line of the programs of this chapter at work in [WEEK082a.md](WEEK082a.md).

---

## Part 6: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. How often?

A wall is 384 units long and 192 high. Its picture has 128 × 128 points. From where to where do `u` and `v` go? How many times is the picture there?

### 2. Which pieces?

Our room has the floor 0 and the ceiling 128. Say for each neighbor which pieces the line shows, and how high they are.

| **Neighbor: floor, ceiling** | **Upper** | **Lower** | **Opening** |
| ---------------------------- | --------- | --------- | ----------- |
| 0, 128                       |           |           |             |
| 24, 128                      |           |           |             |
| 0, 72                        |           |           |             |
| 0, 0                         |           |           |             |
| 40, 100                      |           |           |             |
| −16, 160                     |           |           |             |

### 3. What is it?

Two of the neighbors from task 2 have names that you know: a step and a closed door. Which ones? One of them is a window. Can the player, 56 units high, get through it?

### 4. Be the repair shop

In `broken.asm` the switch hangs upside down on the wall. Find the numbers that must be swapped.

![broken](broken.png)

![fixed](fixed.png)

*Wrong and right.*

### 5. Tiles

Write `tiles.asm`: the wall from `one.asm`, but with the picture four times. Then let `u` go from 0.5 to 2.5. What changes? In the editor this is called *offset*.

### 6. Open the door

Write `door.asm`. Room 3 of our map is the door. In each picture, its ceiling goes up by 40 units per second, but never above 120. Which four instructions are enough for the movement?

### 7. A broken lamp

Write `flicker.asm`. The light of the hall (room 5) gets a random value between 80 and 255 in each picture. Then make it look better: change it only ten times in a second.

### 8. For the game

Bring your own texture from the last chapter into the world! In `poster.asm` the program paints the pattern on the canvas, sends it with `rlLoadTexture` to the card and puts the number into the entry of the picture `OCONCI30`. All walls with this picture change at once. Why does nobody notice the exchange?

![poster](poster.png)

*Your own art gallery.*

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 7: Review

1. Which five numbers belong to a corner?
2. What happens if `u` is larger than 1?
3. How many units of the map is one point of a picture?
4. Which three pieces can a line with two sides show?
5. What is a step, in the language of walls?
6. Why may the walls be drawn in any order?
7. *Chapter 56:* What does `Get_Wall` give back?
8. *Chapter 55:* Where does a side get its floor and its ceiling from?
9. *Chapter 27:* Why does `Draw_Side` keep its values in `rbx`, `r12` and `r13`?

---

## Part 8: The Programs of This Week

All programs of this chapter lie in the folder `WEEK082`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK082
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | A program with a mistake: the picture is upside down. |
| [door.asm](door.asm) | Solution: a door that opens by itself. |
| [fixed.asm](fixed.asm) | Solution: rows of a picture count from the top to the bottom. *(solution of an exercise)* |
| [flicker.asm](flicker.asm) | Solution: a broken lamp in the hall. *(solution of an exercise)* |
| [one.asm](one.asm) | One wall with one picture on it. |
| [poster.asm](poster.asm) | Solution: our own picture on all walls of the hall. *(solution of an exercise)* |
| [tiles.asm](tiles.asm) | Solution: the same picture four times. |
| [walls.asm](walls.asm) | All walls of the map, with their pictures. |

A program with the 3D engine is built by the script of the engine:

```powershell
PS> ..\engine\build.ps1 broken
PS> .\broken.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK082a.md](WEEK082a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [57-walls.pdf](../textbook/steps/57-walls.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. A line between two rooms has an upper, a middle and a lower piece.
2. The heights of the sectors decide which pieces exist.
3. Change one height, and a door opens.
4. Walls are made new in every picture.

---

## Glossary

|                          |                                              |
| ------------------------ | -------------------------------------------- |
| **u and v**              | The place in a picture, from 0 to 1.         |
| **upper, middle, lower** | The three pieces of a wall with an opening.  |
| **unpegged**             | A flag: the picture hangs from another edge. |
| **offset**               | How far a picture is moved on its wall.      |

---

## Additional Resources

- [Slides of this week](WEEK082-SLIDES.pdf)
- [Every step in GDB](WEEK082a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/57-walls.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 81](../WEEK081/WEEK081.md) | [All weeks](../README.md#syllabus) | [Week 83](../WEEK083/WEEK083.md)
