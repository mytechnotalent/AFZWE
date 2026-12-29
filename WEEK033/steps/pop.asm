;
; FILE: pop.asm
;
; DESCRIPTION:
; Shows step by step what pop does.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 27, 2026
; UPDATE DATE: December 27, 2026
;

global main                                                     ; let the linker see main

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   A few steps to watch in the debugger.
;
; @details Go through them one at a time and look at the registers.
;
; @param   None
; @retval  eax  does not matter here
;
main:
.main_Steps:
  mov       rax, 7                                              ; load a number
  push      rax                                                 ; put it on the stack
  mov       rax, 0                                              ; forget it
  pop       rcx                                                 ; take it from the stack
  ret                                                           ; return to Windows
