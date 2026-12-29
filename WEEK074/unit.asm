;
; FILE: unit.asm
;
; DESCRIPTION:
; Solution: makes arrows that are one unit long.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Length                                                   ; measures the length of an arrow
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Form:
  db        "%5.0f %5.0f   ->  %6.3f %6.3f", 10, 0              ; one line
Ways:
  dd        30.0, 40.0, 5.0, 0.0                                ; X and Y of two arrows
  dd        -2.0, 2.0, 0.0, -900.0                              ; and two more
Ways_End:

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Short_X:
  resd      1                                                   ; X of the short arrow
Short_Y:
  resd      1                                                   ; Y of the short arrow

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Divides four arrows by their length.
;
; @details The direction stays, only the length changes.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 48                                             ; reserve space on the stack
  lea       rbx, [Ways]                                         ; begin with the first arrow
.main_Next:
  movss     xmm0, [rbx]                                         ; load X
  movss     xmm1, [rbx+4]                                       ; load Y
  call      Length                                              ; how long is it?
  movss     xmm1, [rbx]                                         ; load X
  divss     xmm1, xmm0                                          ; divide it by the length
  movss     [Short_X], xmm1                                     ; keep it
  movss     xmm1, [rbx+4]                                       ; load Y
  divss     xmm1, xmm0                                          ; divide it by the length
  movss     [Short_Y], xmm1                                     ; keep it
  lea       rcx, [Form]                                         ; load address of the line
  cvtss2sd  xmm1, [rbx]                                         ; X with 64 bits
  movq      rdx, xmm1                                           ; the copy for printf
  cvtss2sd  xmm2, [rbx+4]                                       ; Y with 64 bits
  movq      r8, xmm2                                            ; the copy for printf
  cvtss2sd  xmm3, [Short_X]                                     ; the new X with 64 bits
  movq      r9, xmm3                                            ; the copy for printf
  cvtss2sd  xmm0, [Short_Y]                                     ; the new Y with 64 bits
  movsd     [rsp+32], xmm0                                      ; it is place 5
  call      printf                                              ; show the line
  add       rbx, 8                                              ; go to the next arrow
  lea       rax, [Ways_End]                                     ; load address behind the last one
  cmp       rbx, rax                                            ; compare both
  jb        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 48                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
