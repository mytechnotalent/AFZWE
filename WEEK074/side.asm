;
; FILE: side.asm
;
; DESCRIPTION:
; Solution: green points are on the left, red ones on the right.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Close_Screen                                             ; closes the window
extern Cross                                                    ; finds the side of an arrow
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
; @brief   Asks on which side of the guard the points are.
;
; @details The screen is upside down, so left is below 0.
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
  call      Cross                                               ; on which side is it?
  xorps     xmm1, xmm1                                          ; load 0
  comiss    xmm0, xmm1                                          ; compare with 0
  jp        .main_Draw                                          ; branch if it is no number
  je        .main_Draw                                          ; branch if it is straight ahead
  mov       r14d, RED                                           ; expect the right side
  ja        .main_Draw                                          ; branch if that is so
  mov       r14d, GREEN                                         ; it is on the left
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
