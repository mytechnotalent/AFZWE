;
; FILE: spiral.asm
;
; DESCRIPTION:
; Solution: the radius grows with the angle.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Close_Screen                                             ; closes the window
extern Cosine                                                   ; calculates the cosine of an angle
extern DrawRectangle                                            ; draws a filled box
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Show_Picture                                             ; shows the finished picture
extern Sine                                                     ; calculates the sine of an angle

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Circle", 0                                         ; title of the window
Middle_X:
  dd        320.0                                               ; middle of the window
Middle_Y:
  dd        200.0                                               ; middle of the window
Grow:
  dd        0.6                                                 ; pixels for each step
Small_Step:
  dd        5.0                                                 ; degrees between two points

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Angle:
  resd      1                                                   ; angle of this point
Radius:
  resd      1                                                   ; pixels from the middle

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws a spiral.
;
; @details Only one more addition makes it out of a circle.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 48                                             ; reserve space on the stack
  lea       rcx, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  mov       dword [Angle], 0                                    ; begin in the east
  mov       dword [Radius], 0                                   ; begin in the middle
  mov       r13d, 288                                           ; four turns with 72 points
.main_Point:
  movss     xmm0, [Angle]                                       ; load the angle
  call      Cosine                                              ; its cosine
  mulss     xmm0, [Radius]                                      ; as far as the radius
  addss     xmm0, [Middle_X]                                    ; from the middle
  cvtss2si  ebx, xmm0                                           ; X as a whole number
  movss     xmm0, [Angle]                                       ; load the angle
  call      Sine                                                ; its sine
  mulss     xmm0, [Radius]                                      ; as far as the radius
  movss     xmm1, [Middle_Y]                                    ; load the middle
  subss     xmm1, xmm0                                          ; the screen counts down
  cvtss2si  r12d, xmm1                                          ; Y as a whole number
  mov       ecx, ebx                                            ; load X
  mov       edx, r12d                                           ; load Y
  mov       r8d, 4                                              ; load the width
  mov       r9d, 4                                              ; load the height
  mov       dword [rsp+32], GREEN                               ; load the color
  call      DrawRectangle                                       ; draw the point
  movss     xmm0, [Angle]                                       ; load the angle
  addss     xmm0, [Small_Step]                                  ; a little further
  movss     [Angle], xmm0                                       ; store it
  movss     xmm0, [Radius]                                      ; load the radius
  addss     xmm0, [Grow]                                        ; a little more
  movss     [Radius], xmm0                                      ; store it
  dec       r13d                                                ; one point less to do
  jnz       .main_Point                                         ; repeat for all
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 48                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
