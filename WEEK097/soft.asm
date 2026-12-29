;
; FILE: soft.asm
;
; DESCRIPTION:
; Solution: a copy follows the places of the host softly.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Places:
  dd        0.0, 60.0, 60.0, 120.0                              ; what the host says
Places_End:
Part:
  dd        0.5                                                 ; part of the way in each picture
Form:
  db        "host %4.0f   copy %6.2f", 10, 0                    ; one line

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Copy:
  resd      1                                                   ; place of the copy

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Moves a copy to the place that the host sends.
;
; @details The host speaks at every second picture only.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rbx, [Places]                                       ; begin with the first place
.main_Place:
  mov       r12d, 2                                             ; two pictures for each place
.main_Picture:
  movss     xmm0, [rbx]                                         ; load the goal
  subss     xmm0, [Copy]                                        ; way to it
  mulss     xmm0, [Part]                                        ; only a part of it
  addss     xmm0, [Copy]                                        ; from the old place
  movss     [Copy], xmm0                                        ; the copy is there now
  lea       rcx, [Form]                                         ; load address of the line
  cvtss2sd  xmm1, [rbx]                                         ; printf wants 64 bits
  movq      rdx, xmm1                                           ; the copy for printf
  cvtss2sd  xmm2, [Copy]                                        ; printf wants 64 bits
  movq      r8, xmm2                                            ; the copy for printf
  call      printf                                              ; show the line
  dec       r12d                                                ; one picture less
  jnz       .main_Picture                                       ; repeat
  add       rbx, 4                                              ; go to the next place
  lea       rax, [Places_End]                                   ; load address behind the last one
  cmp       rbx, rax                                            ; compare both
  jb        .main_Place                                         ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
