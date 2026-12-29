;
; FILE: table.asm
;
; DESCRIPTION:
; Length, dot product and cross product of some arrows.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Cross                                                    ; finds the side of an arrow
extern Dot                                                      ; measures how two arrows agree
extern Length                                                   ; measures the length of an arrow
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Form:
  db        "%5.0f %5.0f   length %5.1f"                        ; the first half of a line
  db        "   dot %6.0f   cross %6.0f", 10, 0                 ; and the second half
Look:
  dd        10.0, 0.0                                           ; arrow to the east
Ways:
  dd        30.0, 40.0, 30.0, -40.0                             ; X and Y of two arrows
  dd        -30.0, 40.0, 50.0, 0.0                              ; two more
  dd        0.0, 50.0, -50.0, 0.0                               ; and the last two
Ways_End:

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
How_Long:
  resd      1                                                   ; length of the arrow
Agree:
  resd      1                                                   ; the dot product
Which_Side:
  resd      1                                                   ; the cross product

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Compares six arrows with one that points to the east.
;
; @details See how the signs change.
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
  movss     [How_Long], xmm0                                    ; keep it
  movss     xmm0, [Look]                                        ; load X of the first arrow
  movss     xmm1, [Look+4]                                      ; load Y of the first arrow
  movss     xmm2, [rbx]                                         ; load X of the second arrow
  movss     xmm3, [rbx+4]                                       ; load Y of the second arrow
  call      Dot                                                 ; do they agree?
  movss     [Agree], xmm0                                       ; keep it
  movss     xmm0, [Look]                                        ; load X of the first arrow
  movss     xmm1, [Look+4]                                      ; load Y of the first arrow
  movss     xmm2, [rbx]                                         ; load X of the second arrow
  movss     xmm3, [rbx+4]                                       ; load Y of the second arrow
  call      Cross                                               ; on which side is it?
  movss     [Which_Side], xmm0                                  ; keep it
  lea       rcx, [Form]                                         ; load address of the line
  cvtss2sd  xmm1, [rbx]                                         ; X with 64 bits
  movq      rdx, xmm1                                           ; the copy for printf
  cvtss2sd  xmm2, [rbx+4]                                       ; Y with 64 bits
  movq      r8, xmm2                                            ; the copy for printf
  cvtss2sd  xmm3, [How_Long]                                    ; the length with 64 bits
  movq      r9, xmm3                                            ; the copy for printf
  cvtss2sd  xmm0, [Agree]                                       ; the dot product with 64 bits
  movsd     [rsp+32], xmm0                                      ; it is place 5
  cvtss2sd  xmm0, [Which_Side]                                  ; the cross product with 64 bits
  movsd     [rsp+40], xmm0                                      ; it is place 6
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
