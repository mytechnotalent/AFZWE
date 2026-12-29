;
; FILE: points.asm
;
; DESCRIPTION:
; Shows how far things get small on the screen.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern printf                                                   ; writes text on the screen
extern To_Screen                                                ; finds the point on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Form:
  db        "depth %5.0f   x %6.1f   y %6.1f", 10, 0            ; one line
To_The_Right:
  dd        50.0                                                ; units to the right
Up:
  dd        50.0                                                ; units to the top
Depths:
  dd        50.0, 100.0, 200.0                                  ; units to the front
  dd        400.0, 800.0, 100000.0                              ; and much farther
Depths_End:

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Found_X:
  resd      1                                                   ; X on the screen
Found_Y:
  resd      1                                                   ; Y on the screen

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Moves one point farther and farther away.
;
; @details It comes nearer to the middle, 320 and 200.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Depths]                                       ; begin with the first depth
.main_Next:
  movss     xmm0, [To_The_Right]                                ; load the way to the right
  movss     xmm1, [Up]                                          ; load the way to the top
  movss     xmm2, [rbx]                                         ; load the way to the front
  call      To_Screen                                           ; where is it on the screen?
  movss     [Found_X], xmm0                                     ; keep X
  movss     [Found_Y], xmm1                                     ; keep Y
  lea       rcx, [Form]                                         ; load address of the line
  cvtss2sd  xmm1, [rbx]                                         ; printf wants 64 bits
  movq      rdx, xmm1                                           ; the copy for printf
  cvtss2sd  xmm2, [Found_X]                                     ; printf wants 64 bits
  movq      r8, xmm2                                            ; the copy for printf
  cvtss2sd  xmm3, [Found_Y]                                     ; printf wants 64 bits
  movq      r9, xmm3                                            ; the copy for printf
  call      printf                                              ; show the line
  add       rbx, 4                                              ; go to the next depth
  lea       rax, [Depths_End]                                   ; load address behind the last one
  cmp       rbx, rax                                            ; compare both
  jb        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
