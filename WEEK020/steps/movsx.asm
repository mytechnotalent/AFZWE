;
; FILE: movsx.asm
;
; DESCRIPTION:
; Shows step by step what movsx does.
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
  mov       cl, -5                                              ; a small number below zero
  movzx     eax, cl                                             ; make it large with zeros
  movsx     edx, cl                                             ; make it large with its sign
  ret                                                           ; return to Windows
