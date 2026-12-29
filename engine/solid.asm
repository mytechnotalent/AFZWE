;
; FILE: solid.asm
;
; DESCRIPTION:
; Stops bodies at walls and lets them climb and fall.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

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
