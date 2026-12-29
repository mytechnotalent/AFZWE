;
; FILE: trace.asm
;
; DESCRIPTION:
; Follows a straight way and finds the first line in it.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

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
