;
; FILE: radar.asm
;
; DESCRIPTION:
; Solution: finds the angle from a guard to the player.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Angle_Of                                                 ; finds the angle of a direction
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Form:
  db        "way %4.0f %4.0f  angle %6.1f", 10, 0               ; one line
Ways:
  dd        10.0, 0.0, 10.0, 10.0                               ; X and Y of two ways
  dd        0.0, 5.0, -7.0, 0.0                                 ; two more
  dd        -3.0, -3.0, 4.0, -8.0                               ; and the last two
Ways_End:

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Found:
  resd      1                                                   ; angle that was found

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Prints the angle for six directions.
;
; @details Angle_Of is nearly exact, a quarter of a degree at most is wrong.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Ways]                                         ; begin with the first way
.main_Next:
  movss     xmm0, [rbx]                                         ; load X
  movss     xmm1, [rbx+4]                                       ; load Y
  call      Angle_Of                                            ; which direction is it?
  movss     [Found], xmm0                                       ; keep it
  lea       rcx, [Form]                                         ; load address of the line
  cvtss2sd  xmm1, [rbx]                                         ; printf wants 64 bits
  movq      rdx, xmm1                                           ; the copy for printf
  cvtss2sd  xmm2, [rbx+4]                                       ; printf wants 64 bits
  movq      r8, xmm2                                            ; the copy for printf
  cvtss2sd  xmm3, [Found]                                       ; printf wants 64 bits
  movq      r9, xmm3                                            ; the copy for printf
  call      printf                                              ; show the line
  add       rbx, 8                                              ; go to the next way
  lea       rax, [Ways_End]                                     ; load address behind the last one
  cmp       rbx, rax                                            ; compare both
  jb        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
