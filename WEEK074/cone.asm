;
; FILE: cone.asm
;
; DESCRIPTION:
; Solution: the guard sees only a cone with 90 degrees, 220 pixels far.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Close_Screen                                             ; closes the window
extern Dot                                                      ; measures how two arrows agree
extern DrawLine                                                 ; draws a line
extern DrawRectangle                                            ; draws a filled box
extern Length                                                   ; measures the length of an arrow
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
Far_End:
  dd        220.0                                               ; the guard sees no farther
Cosine_45:
  dd        0.70710678                                          ; cosine of 45 degrees

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Way_X:
  resd      1                                                   ; way to the point, across
Way_Y:
  resd      1                                                   ; way to the point, down
Needed:
  resd      1                                                   ; smallest dot product

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Asks for 160 points if a guard sees them.
;
; @details The dot product is compared with the length.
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
  movss     xmm0, [Way_X]                                       ; load the way, across
  movss     xmm1, [Way_Y]                                       ; load the way, down
  call      Length                                              ; how far is it?
  comiss    xmm0, [Far_End]                                     ; is it too far?
  ja        .main_Draw                                          ; branch if it is
  mulss     xmm0, [Cosine_45]                                   ; so large must the dot product be
  movss     [Needed], xmm0                                      ; keep it
  movss     xmm0, [Look_X]                                      ; load where it looks, across
  movss     xmm1, [Look_Y]                                      ; load where it looks, down
  movss     xmm2, [Way_X]                                       ; load the way, across
  movss     xmm3, [Way_Y]                                       ; load the way, down
  call      Dot                                                 ; do both arrows agree?
  comiss    xmm0, [Needed]                                      ; do they agree enough?
  jbe       .main_Draw                                          ; branch if not
  mov       r14d, GREEN                                         ; the guard sees it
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
