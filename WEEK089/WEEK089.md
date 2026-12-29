# Week 89: Doors and Lifts: The Hand and Things That Move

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

- Find what a straight line hits first
- Use the same function for hands, eyes and bullets
- Move doors and lifts with a small state machine
- Run actions that somebody chose in the editor

This week belongs to **Chapter 62: Doors and lifts** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the second half of the chapter.

## Review from Week 88

Last week was about *Doors and Lifts: The Ray, a Straight Line That Asks Questions*. You should be able to explain these sentences in your own words:

- A ray has a start and a direction
- The smallest distance is the first hit
- One function serves hands, eyes and bullets
- The question itself can be a parameter

---

## Part 1: The hand

`Use_Hand` sends a ray, 72 units long, from the height of the hand to where you look. Its question is `Stops_Hand`: a line with an action counts, and else everything that stops a ray. So you can’t open a door through a wall.

If the line that was hit has an action, `Use_Line` looks for its number in a table:

**`engine/door.asm`**

```nasm
Actions:
  dd        1, 0                                                ; door that closes again
  dq        Use_Door                                            ; function for it
  dd        31, 1                                               ; door that stays open
  dq        Use_Door                                            ; function for it
  dd        62, 0                                               ; lift that comes down and goes up
  dq        Use_Lift                                            ; function for it
  dd        11, 0                                               ; end of the level
  dq        Use_Exit                                            ; function for it
  dd        0, 0                                                ; end of the table
  dq        0                                                   ; no function
```

| **Number** | **What it does**                                             |
| ---------- | ------------------------------------------------------------ |
| 1          | opens the door behind this line; it closes again after 3 seconds |
| 31         | opens the door behind this line forever                      |
| 62         | lowers every lift with the same tag; it goes up again        |
| 11         | ends the level                                               |

These numbers are those of Doom from 1993. The editor knows them and shows them with their names. **You choose in the editor, and the table finds the function.** If you want a new action, you write one function and add one entry to the table.

Do you see what isn’t there? No line says “in room 3 there is a door”. The engine doesn’t know your map. It knows only the rules.

---

## Part 2: Things that move

A door opens, waits, closes. A lift goes down, waits, goes up. Both do the same: **one height of a room goes to a goal, waits, and comes back**. So both use one struct:

**`engine/engine.inc`**

```nasm
struc Mover                                                     ; a moving door or lift, 40 bytes
.sector:
  resq      1                                                   ; address of the room, or 0
.part:
  resq      1                                                   ; address of the height that moves
.state:
  resd      1                                                   ; what it does now
.speed:
  resd      1                                                   ; units in one second
.low:
  resd      1                                                   ; lowest height
.high:
  resd      1                                                   ; greatest height
.wait:
  resd      1                                                   ; seconds that it still waits
.home:
  resd      1                                                   ; state to which it goes back
endstruc
```

`part` is the clever field. It is the **address of the height** that moves: `Sector.ceiling` for a door, `Sector.floor` for a lift. `Step_Mover` just changes the float at this address and doesn’t care what it is.

`state` says what is going on. This is a state machine, as in chapter 48:

![Figure](img/WEEK089-FIG01.svg)

*The life of a door. For a lift, up and down are swapped.*

How high does the door open? Up to the lowest ceiling of its neighbors, minus 4 units, so that a small edge can be seen. `Lowest_Around` looks at all lines of the room for it. And a lift goes down to the lowest floor around. So you never have to write a height anywhere. The map says it.

### Nobody gets squashed

After every little movement, `Step_Mover` asks: **does the player still fit?** That is `Can_Stand` from the last chapter. If not, the old height comes back, and the state becomes `RISE`. A door that would hit your head opens again.

---

## Part 3: The code of this lesson

First the ray:

**`engine/trace.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Line_List                                                ; all lines of the map

global Ray                                                      ; a straight way: start and arrow
global Ray_End                                                  ; which part of the way is free
global Stops_Ray                                                ; asks if a line stops the ray
global Follow_Ray                                               ; finds the first line that counts
global Aim_Ray                                                  ; points the ray at a place

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Full:
  dd        1.0                                                 ; the end of the way
Never:
  dd        2.0                                                 ; a way ends at 1, never at 2

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Ray:
  resd      6                                                   ; X, Y, height, and three ways
Ray_End:
  resd      1                                                   ; from 0 to 1, or 2 if all is free
Edge_X:
  resd      1                                                   ; arrow of the line, X
Edge_Y:
  resd      1                                                   ; arrow of the line, Y
Here:
  resd      1                                                   ; part of the way to this line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Finds where the ray crosses a line.
;
; @details Two cross products say it, one more makes it a part.
;
; @param   rcx  address of the line
; @retval  xmm0  part of the way from 0 to 1, or 2
;
Cross_Line:
.Cross_Line_Start:
  movss     xmm0, [rcx+Line.x2]                                 ; load the end, X
  subss     xmm0, [rcx+Line.x1]                                 ; the line as an arrow, X
  movss     xmm1, [rcx+Line.y2]                                 ; load the end, Y
  subss     xmm1, [rcx+Line.y1]                                 ; the line as an arrow, Y
  movss     xmm2, [Ray+12]                                      ; load the arrow of the ray, X
  movss     xmm3, [Ray+16]                                      ; load the arrow of the ray, Y
  movss     xmm4, [rcx+Line.x1]                                 ; load the start, X
  subss     xmm4, [Ray]                                         ; arrow to the start of the line, X
  movss     xmm5, [rcx+Line.y1]                                 ; load the start, Y
  subss     xmm5, [Ray+4]                                       ; arrow to the start of the line, Y
  movss     [Edge_X], xmm0                                      ; keep X of the line
  movss     [Edge_Y], xmm1                                      ; keep Y of the line
  mulss     xmm1, xmm2                                          ; ray X times line Y
  mulss     xmm0, xmm3                                          ; ray Y times line X
  subss     xmm1, xmm0                                          ; cross product of ray and line
  xorps     xmm0, xmm0                                          ; load 0
  comiss    xmm1, xmm0                                          ; do they run side by side?
  je        .Cross_Line_None                                    ; branch if they do
  mulss     xmm2, xmm5                                          ; ray X times arrow Y
  mulss     xmm3, xmm4                                          ; ray Y times arrow X
  subss     xmm3, xmm2                                          ; cross product of arrow and ray
  movaps    xmm0, xmm3                                          ; copy it
  divss     xmm0, xmm1                                          ; which part of the line is it?
  xorps     xmm3, xmm3                                          ; load 0
  comiss    xmm0, xmm3                                          ; before the start?
  jb        .Cross_Line_None                                    ; branch if it is
  comiss    xmm0, [Full]                                        ; behind the end?
  ja        .Cross_Line_None                                    ; branch if it is
  mulss     xmm4, [Edge_Y]                                      ; arrow X times line Y
  mulss     xmm5, [Edge_X]                                      ; arrow Y times line X
  subss     xmm4, xmm5                                          ; cross product of arrow and line
  divss     xmm4, xmm1                                          ; which part of the ray is it?
  movaps    xmm0, xmm4                                          ; load the result
  comiss    xmm0, xmm3                                          ; is it behind us?
  jb        .Cross_Line_None                                    ; branch if it is
  comiss    xmm0, [Full]                                        ; is it too far?
  jbe       .Cross_Line_Done                                    ; branch if not
.Cross_Line_None:
  movss     xmm0, [Never]                                       ; the ray doesn't touch the line
.Cross_Line_Done:
  ret                                                           ; return to caller

;
; @brief   Asks if a line stops the ray.
;
; @details The ray can pass above a step and below a ceiling.
;
; @param   rcx  address of the line
; @param   xmm0  part of the way
; @retval  eax  1 if it stops it, else 0
;
Stops_Ray:
.Stops_Ray_Start:
  mov       eax, 1                                              ; expect yes
  mov       r10, [rcx+Line.back]                                ; load the other side
  test      r10, r10                                            ; is there one?
  jz        .Stops_Ray_Done                                     ; branch if not, it is a wall
  mov       r11, [rcx+Line.front]                               ; load the right side
  mov       r10, [r10+Side.sector]                              ; load the room on the left
  mov       r11, [r11+Side.sector]                              ; load the room on the right
  movss     xmm1, [Ray+20]                                      ; load how much the ray climbs
  mulss     xmm1, xmm0                                          ; up to this line
  addss     xmm1, [Ray+8]                                       ; height of the ray at the line
  comiss    xmm1, [r10+Sector.floor]                            ; compare with one floor
  jb        .Stops_Ray_Done                                     ; branch if it hits the step
  comiss    xmm1, [r11+Sector.floor]                            ; compare with the other floor
  jb        .Stops_Ray_Done                                     ; branch if it hits the step
  comiss    xmm1, [r10+Sector.ceiling]                          ; compare with one ceiling
  ja        .Stops_Ray_Done                                     ; branch if it hits the wall above
  comiss    xmm1, [r11+Sector.ceiling]                          ; compare with the other one
  ja        .Stops_Ray_Done                                     ; branch if it hits the wall above
  xor       eax, eax                                            ; no, the ray goes on
.Stops_Ray_Done:
  ret                                                           ; return to caller

;
; @brief   Finds the first line that counts.
;
; @details The function in rcx decides which lines count.
;
; @param   rcx  address of the function
; @retval  rax  address of the line, or 0
;
Follow_Ray:
.Follow_Ray_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       r14, rcx                                            ; keep the function
  mov       eax, [Never]                                        ; expect a free way
  mov       [Ray_End], eax                                      ; nothing is in it so far
  xor       r13d, r13d                                          ; no line so far
  mov       rbx, [Line_List+List.items]                         ; begin with the first line
  mov       r12d, [Line_List+List.count]                        ; load the number of lines
.Follow_Ray_Next:
  mov       rcx, rbx                                            ; load the line
  call      Cross_Line                                          ; does the ray cross it?
  comiss    xmm0, [Ray_End]                                     ; is it the nearest one so far?
  jae       .Follow_Ray_Skip                                    ; branch if not
  movss     [Here], xmm0                                        ; keep the place
  mov       rcx, rbx                                            ; load the line
  call      r14                                                 ; does this line count?
  test      eax, eax                                            ; is the answer no?
  jz        .Follow_Ray_Skip                                    ; branch if it is
  mov       eax, [Here]                                         ; load the place
  mov       [Ray_End], eax                                      ; the ray ends there
  mov       r13, rbx                                            ; keep the line
.Follow_Ray_Skip:
  add       rbx, Line_size                                      ; go to the next line
  dec       r12d                                                ; one less to do
  jnz       .Follow_Ray_Next                                    ; repeat for all
  mov       rax, r13                                            ; load the result
.Follow_Ray_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Points the ray at a place.
;
; @details Both places are X, Y and height.
;
; @param   rcx  address of the start
; @param   rdx  address of the end
; @retval  None
;
Aim_Ray:
.Aim_Ray_Start:
  mov       rax, [rcx]                                          ; load X and Y at once
  mov       [Ray], rax                                          ; the ray begins there
  mov       eax, [rcx+8]                                        ; load the height
  mov       [Ray+8], eax                                        ; the ray begins there
  movss     xmm0, [rdx]                                         ; load X of the end
  subss     xmm0, [rcx]                                         ; way from the start
  movss     [Ray+12], xmm0                                      ; store it
  movss     xmm0, [rdx+4]                                       ; load Y of the end
  subss     xmm0, [rcx+4]                                       ; way from the start
  movss     [Ray+16], xmm0                                      ; store it
  movss     xmm0, [rdx+8]                                       ; load the height of the end
  subss     xmm0, [rcx+8]                                       ; way from the start
  movss     [Ray+20], xmm0                                      ; store it
  ret                                                           ; return to caller
```

Then doors, lifts and actions:

**`engine/door.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Can_Stand                                                ; asks if a body can stand there
extern Cosine                                                   ; calculates the cosine of an angle
extern Follow_Ray                                               ; finds the first line that counts
extern Line_List                                                ; all lines of the map
extern memset                                                   ; fills memory with one byte
extern Player                                                   ; the player as a body
extern Ray                                                      ; a straight way: start and arrow
extern Sector_List                                              ; all rooms of the map
extern Sine                                                     ; calculates the sine of an angle
extern Sounds_Wanted                                            ; sounds that somebody asked for
extern Step                                                     ; seconds since the last picture
extern Stops_Ray                                                ; asks if a line stops the ray

global Level_Done                                               ; says if the level is finished
global Open_Door                                                ; opens a door
global Lower_Lift                                               ; brings a lift down
global Use_Line                                                 ; runs the action of a line
global Use_Hand                                                 ; uses what is in front of us
global Move_Doors                                               ; moves all doors and lifts
global Clear_Doors                                              ; forgets all doors and lifts

MOST_MOVERS                   equ 64                            ; doors and lifts that move at once
STAY                          equ 0                             ; state: it stays where it is
RISE                          equ 1                             ; state: it goes up
SINK                          equ 2                             ; state: it goes down
HOLD                          equ 3                             ; state: it waits, then goes back

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Door_Speed:
  dd        70.0                                                ; units in one second
Lift_Speed:
  dd        140.0                                               ; units in one second
Wait_Time:
  dd        3.0                                                 ; seconds that a door stays open
Door_Gap:
  dd        4.0                                                 ; an open door still shows a little
Hand_Reach:
  dd        72.0                                                ; how far the player can reach
Hand_Height:
  dd        36.0                                                ; height of the hand
Very_High:
  dd        32000.0                                             ; higher than any room
Actions:
  dd        1, 0                                                ; door that closes again
  dq        Use_Door                                            ; function for it
  dd        31, 1                                               ; door that stays open
  dq        Use_Door                                            ; function for it
  dd        62, 0                                               ; lift that comes down and goes up
  dq        Use_Lift                                            ; function for it
  dd        11, 0                                               ; end of the level
  dq        Use_Exit                                            ; function for it
  dd        0, 0                                                ; end of the table
  dq        0                                                   ; no function

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
  alignb    8                                                   ; begin at a multiple of 8
Movers:
  resb      MOST_MOVERS*Mover_size                              ; all doors and lifts that move
Lowest:
  resd      1                                                   ; lowest height so far
Old_Height:
  resd      1                                                   ; height before this step
Level_Done:
  resd      1                                                   ; 1 if it is

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Finds free room for a door or lift.
;
; @details A room that moves already is left alone.
;
; @param   rcx  address of the room
; @retval  rax  address of the entry, or 0
;
Free_Mover:
.Free_Mover_Start:
  xor       eax, eax                                            ; expect no
  cmp       qword [rcx+Sector.mover], 0                         ; does it move already?
  jne       .Free_Mover_Done                                    ; branch if it does
  lea       r10, [Movers]                                       ; begin with the first entry
  mov       r11d, MOST_MOVERS                                   ; load the number of entries
.Free_Mover_Next:
  cmp       qword [r10+Mover.sector], 0                         ; is it free?
  je        .Free_Mover_Found                                   ; branch if it is
  add       r10, Mover_size                                     ; go to the next one
  dec       r11d                                                ; one less to look at
  jnz       .Free_Mover_Next                                    ; repeat
  ret                                                           ; return to caller, all are used
.Free_Mover_Found:
  mov       [r10+Mover.sector], rcx                             ; now it belongs to this room
  mov       [rcx+Sector.mover], r10                             ; and the room knows it
  mov       rax, r10                                            ; load the result
.Free_Mover_Done:
  ret                                                           ; return to caller

;
; @brief   Finds the room on the other side of a line.
;
; @details A line that doesn't touch our room gives 0.
;
; @param   rcx  address of the line
; @param   rdx  address of our room
; @retval  rax  address of the other room, or 0
;
Other_Room:
.Other_Room_Start:
  xor       eax, eax                                            ; expect none
  mov       r10, [rcx+Line.back]                                ; load the left side
  test      r10, r10                                            ; is there one?
  jz        .Other_Room_Done                                    ; branch if not
  mov       r10, [r10+Side.sector]                              ; load its room
  mov       r11, [rcx+Line.front]                               ; load the right side
  mov       r11, [r11+Side.sector]                              ; load its room
  cmp       r10, rdx                                            ; is our room on the left?
  cmove     rax, r11                                            ; the other one is on the right
  cmp       r11, rdx                                            ; is our room on the right?
  cmove     rax, r10                                            ; then the other one is on the left
.Other_Room_Done:
  ret                                                           ; return to caller

;
; @brief   Finds the lowest height of all rooms around.
;
; @details It works for floors and for ceilings.
;
; @param   rcx  address of the room
; @param   edx  place of the height in a room
; @param   xmm0  height to begin with
; @retval  xmm0  lowest height
;
Lowest_Around:
.Lowest_Around_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       r13, rcx                                            ; keep the room
  mov       r14d, edx                                           ; keep the place of the height
  movss     [Lowest], xmm0                                      ; keep the lowest one
  mov       rbx, [Line_List+List.items]                         ; begin with the first line
  mov       r12d, [Line_List+List.count]                        ; load the number of lines
.Lowest_Around_Next:
  mov       rcx, rbx                                            ; load the line
  mov       rdx, r13                                            ; load our room
  call      Other_Room                                          ; is there a room behind it?
  test      rax, rax                                            ; is the answer no?
  jz        .Lowest_Around_Skip                                 ; branch if it is
  movss     xmm0, [rax+r14]                                     ; load its height
  minss     xmm0, [Lowest]                                      ; the lower one counts
  movss     [Lowest], xmm0                                      ; keep it
.Lowest_Around_Skip:
  add       rbx, Line_size                                      ; go to the next line
  dec       r12d                                                ; one less to do
  jnz       .Lowest_Around_Next                                 ; repeat for all
  movss     xmm0, [Lowest]                                      ; load the result
.Lowest_Around_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Opens a door.
;
; @details Its ceiling goes up to the lowest ceiling around.
;
; @param   rcx  address of the room
; @param   edx  1 if it stays open
; @retval  None
;
Open_Door:
.Open_Door_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the room
  mov       r12d, edx                                           ; keep if it stays open
  mov       r13, [rbx+Sector.mover]                             ; does it move already?
  test      r13, r13                                            ; is the answer no?
  jz        .Open_Door_New                                      ; branch if it is
  mov       dword [r13+Mover.state], RISE                       ; a closing door opens again
  jmp       .Open_Door_Pop_Registers                            ; done
.Open_Door_New:
  call      Free_Mover                                          ; get an entry for it
  mov       r13, rax                                            ; keep the entry
  test      rax, rax                                            ; is there one?
  jz        .Open_Door_Pop_Registers                            ; branch if not
  lea       rax, [rbx+Sector.ceiling]                           ; the ceiling is what moves
  mov       [r13+Mover.part], rax                               ; store its address
  mov       dword [r13+Mover.state], RISE                       ; first it goes up
  or        dword [Sounds_Wanted], 1 << SOUND_DOOR              ; ask for a sound
  mov       dword [r13+Mover.home], SINK                        ; and then down again
  mov       eax, STAY                                           ; load the state without a way back
  test      r12d, r12d                                          ; does it stay open?
  cmovz     eax, [r13+Mover.home]                               ; if not, it closes
  mov       [r13+Mover.home], eax                               ; store what comes later
  mov       eax, [Door_Speed]                                   ; load the speed
  mov       [r13+Mover.speed], eax                              ; store it
  mov       eax, [rbx+Sector.floor]                             ; load the floor
  mov       [r13+Mover.low], eax                                ; closed means down to the floor
  mov       rcx, rbx                                            ; load the room
  mov       edx, Sector.ceiling                                 ; look at the ceilings
  movss     xmm0, [Very_High]                                   ; begin with a great height
  call      Lowest_Around                                       ; find the lowest one
  subss     xmm0, [Door_Gap]                                    ; a little below it
  movss     [r13+Mover.high], xmm0                              ; open means up to there
.Open_Door_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Brings a lift down.
;
; @details Its floor goes to the lowest floor around, and later back.
;
; @param   rcx  address of the room
; @retval  None
;
Lower_Lift:
.Lower_Lift_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the room
  call      Free_Mover                                          ; get an entry for it
  mov       r13, rax                                            ; keep the entry
  test      rax, rax                                            ; is there one?
  jz        .Lower_Lift_Pop_Registers                           ; branch if not
  lea       rax, [rbx+Sector.floor]                             ; the floor is what moves
  mov       [r13+Mover.part], rax                               ; store its address
  mov       dword [r13+Mover.state], SINK                       ; first it goes down
  or        dword [Sounds_Wanted], 1 << SOUND_LIFT              ; ask for a sound
  mov       dword [r13+Mover.home], RISE                        ; and then up again
  mov       eax, [Lift_Speed]                                   ; load the speed
  mov       [r13+Mover.speed], eax                              ; store it
  mov       eax, [rbx+Sector.floor]                             ; load the floor
  mov       [r13+Mover.high], eax                               ; up means where it is now
  mov       rcx, rbx                                            ; load the room
  mov       edx, Sector.floor                                   ; look at the floors
  movss     xmm0, [rbx+Sector.floor]                            ; begin with our own one
  call      Lowest_Around                                       ; find the lowest one
  movss     [r13+Mover.low], xmm0                               ; down means there
.Lower_Lift_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Opens the door behind a line.
;
; @details The door is the room on the left side.
;
; @param   rcx  address of the line
; @param   edx  1 if it stays open
; @retval  None
;
Use_Door:
.Use_Door_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       r10, [rcx+Line.back]                                ; load the left side
  test      r10, r10                                            ; is there one?
  jz        .Use_Door_Pop_Registers                             ; branch if not
  mov       rcx, [r10+Side.sector]                              ; load its room
  call      Open_Door                                           ; open it
.Use_Door_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Calls all lifts with the tag of a line.
;
; @details One switch can move many rooms.
;
; @param   rcx  address of the line
; @param   edx  not used
; @retval  None
;
Use_Lift:
.Use_Lift_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       r13d, [rcx+Line.tag]                                ; keep the tag
  mov       rbx, [Sector_List+List.items]                       ; begin with the first room
  mov       r12d, [Sector_List+List.count]                      ; load the number of rooms
.Use_Lift_Next:
  cmp       [rbx+Sector.tag], r13d                              ; does it have this tag?
  jne       .Use_Lift_Skip                                      ; branch if not
  mov       rcx, rbx                                            ; load the room
  call      Lower_Lift                                          ; bring it down
.Use_Lift_Skip:
  add       rbx, Sector_size                                    ; go to the next room
  dec       r12d                                                ; one less to do
  jnz       .Use_Lift_Next                                      ; repeat for all
.Use_Lift_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Ends the level.
;
; @details The game looks at Level_Done in every picture.
;
; @param   rcx  address of the line
; @param   edx  not used
; @retval  None
;
Use_Exit:
.Use_Exit_Store:
  mov       dword [Level_Done], 1                               ; the level is finished
  or        dword [Sounds_Wanted], 1 << SOUND_SWITCH            ; ask for a sound
  ret                                                           ; return to caller

;
; @brief   Runs the action of a line.
;
; @details The table knows the function for each number.
;
; @param   rcx  address of the line
; @retval  eax  1 if there was an action, else 0
;
Use_Line:
.Use_Line_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       eax, [rcx+Line.action]                              ; load the number
  lea       r10, [Actions]                                      ; begin with the first entry
.Use_Line_Next:
  cmp       dword [r10], 0                                      ; is this the end of the table?
  je        .Use_Line_None                                      ; branch if it is
  cmp       [r10], eax                                          ; is it this action?
  je        .Use_Line_Found                                     ; branch if it is
  add       r10, 16                                             ; go to the next entry
  jmp       .Use_Line_Next                                      ; repeat
.Use_Line_Found:
  mov       edx, [r10+4]                                        ; load the second value
  call      [r10+8]                                             ; the table knows the function
  mov       eax, 1                                              ; something happened
  jmp       .Use_Line_Pop_Registers                             ; done
.Use_Line_None:
  xor       eax, eax                                            ; nobody knows this action
.Use_Line_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Asks if a line stops the hand.
;
; @details Lines with an action do, and so does every wall.
;
; @param   rcx  address of the line
; @param   xmm0  part of the way
; @retval  eax  1 if it does, else 0
;
Stops_Hand:
.Stops_Hand_Start:
  mov       eax, 1                                              ; expect yes
  cmp       dword [rcx+Line.action], 0                          ; is there an action?
  jne       .Stops_Hand_Done                                    ; branch if there is
  jmp       Stops_Ray                                           ; else it must be a wall
.Stops_Hand_Done:
  ret                                                           ; return to caller

;
; @brief   Uses what is in front of us.
;
; @details A short ray goes from the player to the front.
;
; @param   None
; @retval  eax  1 if there was an action, else 0
;
Use_Hand:
.Use_Hand_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rax, [Player+Body.x]                                ; load X and Y at once
  mov       [Ray], rax                                          ; the ray begins there
  movss     xmm0, [Player+Body.z]                               ; load the height of the feet
  addss     xmm0, [Hand_Height]                                 ; the hand is above them
  movss     [Ray+8], xmm0                                       ; the ray begins there
  mov       dword [Ray+20], 0                                   ; it doesn't climb
  movss     xmm0, [Player+Body.angle]                           ; load the angle
  call      Cosine                                              ; its cosine
  mulss     xmm0, [Hand_Reach]                                  ; as far as the hand reaches
  movss     [Ray+12], xmm0                                      ; way of the ray, X
  movss     xmm0, [Player+Body.angle]                           ; load the angle
  call      Sine                                                ; its sine
  mulss     xmm0, [Hand_Reach]                                  ; as far as the hand reaches
  movss     [Ray+16], xmm0                                      ; way of the ray, Y
  lea       rcx, [Stops_Hand]                                   ; this function decides
  call      Follow_Ray                                          ; what is in front?
  test      rax, rax                                            ; is there anything?
  jz        .Use_Hand_Pop_Registers                             ; branch if not
  mov       rcx, rax                                            ; load the line
  call      Use_Line                                            ; use it
.Use_Hand_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Moves one door or lift a little.
;
; @details It is a machine with four states.
;
; @param   rcx  address of the entry
; @retval  None
;
Step_Mover:
.Step_Mover_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the entry
  mov       r12, [rbx+Mover.part]                               ; load address of the height
  mov       eax, [r12]                                          ; load the height
  mov       [Old_Height], eax                                   ; keep it
  movss     xmm0, [rbx+Mover.speed]                             ; units in one second
  mulss     xmm0, [Step]                                        ; units in this picture
  cmp       dword [rbx+Mover.state], RISE                       ; does it go up?
  je        .Step_Mover_Up                                      ; branch if it does
  cmp       dword [rbx+Mover.state], SINK                       ; does it go down?
  je        .Step_Mover_Down                                    ; branch if it does
.Step_Mover_Wait:
  movss     xmm0, [rbx+Mover.wait]                              ; load the time that is left
  subss     xmm0, [Step]                                        ; a little less now
  movss     [rbx+Mover.wait], xmm0                              ; store it
  xorps     xmm1, xmm1                                          ; load 0
  comiss    xmm0, xmm1                                          ; is there time left?
  ja        .Step_Mover_Pop_Registers                           ; branch if there is
  mov       eax, [rbx+Mover.home]                               ; go back now
  mov       [rbx+Mover.state], eax                              ; store the new state
  jmp       .Step_Mover_Pop_Registers                           ; done
.Step_Mover_Up:
  addss     xmm0, [r12]                                         ; the new height
  minss     xmm0, [rbx+Mover.high]                              ; not higher than it should be
  movss     [r12], xmm0                                         ; store it
  comiss    xmm0, [rbx+Mover.high]                              ; is it there?
  jb        .Step_Mover_Check                                   ; branch if not
  mov       rcx, rbx                                            ; load the entry
  mov       edx, RISE                                           ; it was going up
  call      End_Way                                             ; decide what comes next
  jmp       .Step_Mover_Check                                   ; look at the player
.Step_Mover_Down:
  movss     xmm1, [r12]                                         ; load the height
  subss     xmm1, xmm0                                          ; the new height
  maxss     xmm1, [rbx+Mover.low]                               ; not lower than it should be
  movss     [r12], xmm1                                         ; store it
  comiss    xmm1, [rbx+Mover.low]                               ; is it there?
  ja        .Step_Mover_Check                                   ; branch if not
  mov       rcx, rbx                                            ; load the entry
  mov       edx, SINK                                           ; it was going down
  call      End_Way                                             ; decide what comes next
.Step_Mover_Check:
  lea       rcx, [Player]                                       ; load the player
  movss     xmm0, [Player+Body.x]                               ; load X
  movss     xmm1, [Player+Body.y]                               ; load Y
  call      Can_Stand                                           ; does the player still fit?
  test      eax, eax                                            ; is the answer yes?
  jnz       .Step_Mover_Pop_Registers                           ; branch if it is
  mov       eax, [Old_Height]                                   ; load the height from before
  mov       [r12], eax                                          ; nobody gets hurt
  mov       rax, [rbx+Mover.sector]                             ; load the room
  test      rax, rax                                            ; is it already free?
  jz        .Step_Mover_Pop_Registers                           ; branch if it is
  mov       dword [rbx+Mover.state], RISE                       ; a door opens again
.Step_Mover_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Decides what comes at the end of a way.
;
; @details A door that is open waits. A door that is closed is done.
;
; @param   rcx  address of the entry
; @param   edx  way that it went
; @retval  None
;
End_Way:
.End_Way_Start:
  cmp       [rcx+Mover.home], edx                               ; was this the way back?
  je        .End_Way_Free                                       ; branch if it was
  cmp       dword [rcx+Mover.home], STAY                        ; is there no way back?
  je        .End_Way_Free                                       ; branch if there is none
  mov       dword [rcx+Mover.state], HOLD                       ; now it waits
  mov       eax, [Wait_Time]                                    ; load the time
  mov       [rcx+Mover.wait], eax                               ; store it
  ret                                                           ; return to caller
.End_Way_Free:
  mov       r10, [rcx+Mover.sector]                             ; load the room
  mov       qword [r10+Sector.mover], 0                         ; it doesn't move any more
  mov       qword [rcx+Mover.sector], 0                         ; the entry is free again
  ret                                                           ; return to caller

;
; @brief   Moves all doors and lifts.
;
; @details Only entries with a room move.
;
; @param   None
; @retval  None
;
Move_Doors:
.Move_Doors_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rbx, [Movers]                                       ; begin with the first entry
  mov       r12d, MOST_MOVERS                                   ; load the number of entries
.Move_Doors_Next:
  cmp       qword [rbx+Mover.sector], 0                         ; is it free?
  je        .Move_Doors_Skip                                    ; branch if it is
  mov       rcx, rbx                                            ; load the entry
  call      Step_Mover                                          ; move it
.Move_Doors_Skip:
  add       rbx, Mover_size                                     ; go to the next one
  dec       r12d                                                ; one less to do
  jnz       .Move_Doors_Next                                    ; repeat for all
.Move_Doors_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Forgets all doors and lifts.
;
; @details Call it before a new map begins.
;
; @param   None
; @retval  None
;
Clear_Doors:
.Clear_Doors_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Movers]                                       ; load address of the entries
  xor       edx, edx                                            ; fill them with zeros
  mov       r8d, MOST_MOVERS*Mover_size                         ; load the number of bytes
  call      memset                                              ; clear them
  mov       dword [Level_Done], 0                               ; the level is not finished
.Clear_Doors_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller
```

And the program:

**`WEEK089/doors.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern Draw_Floors                                              ; draws all floors and ceilings
extern Draw_Walls                                               ; draws all walls of the map
extern Drop_Body                                                ; puts a body on the floor at once
extern Fall_Body                                                ; lets a body stand or fall
extern IsKeyPressed                                             ; asks if a key was just pressed
extern Load_Colors                                              ; loads the 256 colors of the game
extern Load_Light                                               ; builds our shader
extern Load_Map                                                 ; loads all lists of a map
extern Load_Pictures                                            ; loads all pictures of the map
extern Make_Floors                                              ; cuts the whole map into pieces
extern Move_Body                                                ; moves a body along the walls
extern Move_Doors                                               ; moves all doors and lifts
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
extern Use_Hand                                                 ; uses what is in front of us
extern Walk_Player                                              ; finds the way of the player

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Doors", 0                                          ; title of the window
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
; @brief   Walks through the map and opens doors.
;
; @details The key E uses what is in front of the player.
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
  mov       ecx, 'E'                                            ; load the key
  call      IsKeyPressed                                        ; was it just pressed?
  test      al, al                                              ; is the answer no?
  jz        .main_Doors                                         ; branch if it is
  call      Use_Hand                                            ; use what is in front
.main_Doors:
  call      Move_Doors                                          ; doors and lifts go on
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

![doors](doors.png)

*E was pressed. The door is on its way up.*

> **Try it**
>
> 1. Open the door, stand below it and wait. What happens?
> 2. Go to the lift behind the hall. Call it, ride up, and come down again.
> 3. Change `Lift_Speed` to 20.0, then to 600.0.

---

## Part 4: Common mistakes

- **Nothing moves.** `Move_Doors` must run in every picture, even if nobody presses a key.
- **`IsKeyDown` instead of `IsKeyPressed`.** Then a held key opens the door again and again, 60 times per second.
- **The sign of a cross product is turned.** Then you hit only things **behind** you. (This happened to us while we wrote this engine. No door would open.)
- **A pointer that points to old data.** When a new map is loaded, the rooms lie elsewhere. `Clear_Doors` must forget all movers first.

See every line of the programs of this chapter at work in [WEEK089a.md](WEEK089a.md).

---

## Part 5: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Places on a ray

A ray begins at (100, 200) with the arrow (400, −100). Where is the place for *t* = 0, *t* = 0.5 and *t* = 1? For which *t* is X = 200?

### 2. What does it hit?

A ray begins at the height 36 and climbs 0 units. Behind a line is a room with these heights. Does the line stop the ray?

| **Floor, ceiling** | **Stops it?** |
| ------------------ | ------------- |
| 0, 128             |               |
| 32, 128            |               |
| 40, 128            |               |
| 0, 0               |               |
| 0, 36              |               |
| 0, 30              |               |

### 3. How long is it open?

The door is 128 units high and goes up at 70 units per second, until 4 units are left. Then it waits 3 seconds and closes. How long does all of it take?

### 4. Be the repair shop

In `broken.asm` you stand in front of the door and press E, and nothing happens. The ray hits, the action is found, the mover is ready. Who never gets a turn?

### 5. Range finder

Write `finder.asm`. It sends a ray of 4,000 units from the eye to the front. In the window stands how far the next wall is. The part is in `Ray_End`. What must you multiply?

![finder](finder.png)

*263 units to the wall.*

### 6. Automatic door

Write `open.asm`. The door (room 3, its middle is at 536, 192) opens when the player is less than 150 units away. You need `Length` and `Open_Door`. What does `Open_Door` do if the door is moving already?

### 7. Remote control

Write `remote.asm`. The key R opens the door forever and calls the lift (room 13), from wherever you are.

### 8. For the game

Write `warning.asm`. While the door moves, the light in the start room (room 0) blinks six times per second. How do you find out whether a room is moving? Then make a plan for your own action with the number 200: “all lights of the rooms with this tag go off”. Which function, which entry in the table?

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 6: Review

1. What does *t* mean for a ray?
2. Why does `Follow_Ray` get the address of a function?
3. What does the hand of the player hit?
4. Where do the numbers of the actions come from?
5. Why can doors and lifts use the same code?
6. What happens if a door hits the player?
7. *Chapter 52:* What does a cross product of 0 mean?
8. *Chapter 57:* Why does the picture on a door go up with it?
9. *Chapter 48:* What is a state machine?

---

## Part 7: The Programs of This Week

All programs of this chapter lie in the folder `WEEK089`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK089
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | A program with a mistake: the door doesn't open. |
| [doors.asm](doors.asm) | The key E opens doors and calls lifts. |
| [finder.asm](finder.asm) | Solution: measures how far the next wall is. *(solution of an exercise)* |
| [fixed.asm](fixed.asm) | Solution: Move_Doors must run in every picture. *(solution of an exercise)* |
| [open.asm](open.asm) | Solution: the door opens when you come near. *(solution of an exercise)* |
| [remote.asm](remote.asm) | Solution: a remote control for the door and the lift. *(solution of an exercise)* |
| [warning.asm](warning.asm) | Solution: a warning light while the door moves. *(solution of an exercise)* |

A program with the 3D engine is built by the script of the engine:

```powershell
PS> ..\engine\build.ps1 broken
PS> .\broken.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK089a.md](WEEK089a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [62-doors.pdf](../textbook/steps/62-doors.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. Use looks for the nearest line in front of you.
2. A door has states: closed, opening, open, closing.
3. The number of the action comes from the editor.
4. The engine only moves the height of a sector.

---

## Glossary

|              |                                                              |
| ------------ | ------------------------------------------------------------ |
| **ray**      | A straight line with a start and an arrow.                   |
| **callback** | A function whose address you hand over, so that it is called back. |
| **action**   | A number on a line of the map: what happens when you use it. |
| **tag**      | A number that connects a switch with rooms.                  |
| **mover**    | A door or lift that is on its way.                           |

---

## Additional Resources

- [Slides of this week](WEEK089-SLIDES.pdf)
- [Every step in GDB](WEEK089a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/62-doors.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 88](../WEEK088/WEEK088.md) | [All weeks](../README.md#syllabus) | [Week 90](../WEEK090/WEEK090.md)
