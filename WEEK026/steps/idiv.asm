;
; FILE: idiv.asm
;
; DESCRIPTION:
; Shows step by step what idiv does.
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
  mov       eax, -17                                            ; load a number below zero
  cdq                                                           ; fill edx with its sign
  mov       ecx, 5                                              ; load the divisor
  idiv      ecx                                                 ; divide with a sign
  ret                                                           ; return to Windows
