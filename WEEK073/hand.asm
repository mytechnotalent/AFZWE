;
; FILE: hand.asm
;
; DESCRIPTION:
; Solution: the hand of a clock turns once in a minute.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Close_Screen                                             ; closes the window
extern Cosine                                                   ; calculates the cosine of an angle
extern DrawLine                                                 ; draws a line
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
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
  db        "Circle", 0                                         ; title of the window
Middle_X:
  dd        320.0                                               ; middle of the window
Middle_Y:
  dd        200.0                                               ; middle of the window
Radius:
  dd        150.0                                               ; length of the hand
Angle:
  dd        90.0                                                ; it begins at the top
Per_Second:
  dd        6.0                                                 ; degrees in one second

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws the second hand of a clock.
;
; @details The angle gets smaller, because clocks turn to the right.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 56                                             ; reserve space on the stack
  lea       rcx, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  movss     xmm0, [Step]                                        ; load the time of the picture
  mulss     xmm0, [Per_Second]                                  ; degrees in this time
  movss     xmm1, [Angle]                                       ; load the angle
  subss     xmm1, xmm0                                          ; clocks turn to the right
  movss     [Angle], xmm1                                       ; store it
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
  mov       ecx, 320                                            ; load X of the middle
  mov       edx, 200                                            ; load Y of the middle
  mov       r8d, ebx                                            ; load X of the end
  mov       r9d, r12d                                           ; load Y of the end
  mov       dword [rsp+32], WHITE                               ; load the color
  call      DrawLine                                            ; draw the hand
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
