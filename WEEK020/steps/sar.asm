;
; FILE: sar.asm
;
; DESCRIPTION:
; Shows step by step what sar does.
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
  mov       eax, -20                                            ; load a number below zero
  sar       eax, 1                                              ; divide by 2
  sar       eax, 1                                              ; divide by 2 again
  sar       eax, 1                                              ; and once more
  ret                                                           ; return to Windows
