;
; FILE: trace.asm
;
; DESCRIPTION:
; Exercise: trace this program on paper.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

global main                                                     ; let the linker see main

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Moves numbers over the stack.
;
; @details rsp is 0x3000 at the start. Write only its last digits.
;
; @param   None
; @retval  eax  the last number
;
main:
.main_Start:
  mov       eax, 5                                              ; load a number
  push      rax                                                 ; put it on the stack
  push      7                                                   ; put 7 on the stack
  add       [rsp], rax                                          ; change the top in memory
  pop       rcx                                                 ; take the top off
  pop       rax                                                 ; take the next one off
  add       eax, ecx                                            ; add both
  ret                                                           ; return to Windows
