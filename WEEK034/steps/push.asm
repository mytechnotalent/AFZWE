;
; FILE: push.asm
;
; DESCRIPTION:
; Shows step by step what push does.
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
  mov       rax, 8                                              ; load another number
  push      rax                                                 ; put it on top
  pop       rax                                                 ; clean up the stack
  pop       rax                                                 ; clean up the stack
  ret                                                           ; return to Windows
