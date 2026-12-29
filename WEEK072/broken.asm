;
; FILE: broken.asm
;
; DESCRIPTION:
; A program with a mistake: this should be two calm waves.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Close_Screen                                             ; closes the window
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
Middle_Y:
  dd        200.0                                               ; middle of the window
High:
  dd        120.0                                               ; pixels from the middle to the top
Not_Degrees:
  dd        57.29578                                            ; 180 divided by pi

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws the sine of all numbers from 0 to 639.
;
; @details The angle is calculated before each point.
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
  xor       ebx, ebx                                            ; begin at the left edge
.main_Point:
  cvtsi2ss  xmm0, ebx                                           ; load X as a float
  mulss     xmm0, [Not_Degrees]                                 ; make it an angle
  call      Sine                                                ; its sine
  mulss     xmm0, [High]                                        ; as a number of pixels
  movss     xmm1, [Middle_Y]                                    ; load the middle
  subss     xmm1, xmm0                                          ; the screen counts down
  cvtss2si  r12d, xmm1                                          ; Y as a whole number
  mov       ecx, ebx                                            ; load X
  mov       edx, r12d                                           ; load Y
  mov       r8d, 4                                              ; load the width
  mov       r9d, 4                                              ; load the height
  mov       dword [rsp+32], GREEN                               ; load the color
  call      DrawRectangle                                       ; draw the point
  add       ebx, 2                                              ; two pixels to the right
  cmp       ebx, WIDTH                                          ; compare with the right edge
  jb        .main_Point                                         ; repeat for all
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
