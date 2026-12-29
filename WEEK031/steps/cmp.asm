;
; FILE: cmp.asm
;
; DESCRIPTION:
; Shows step by step what cmp does.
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
  mov       eax, 10                                             ; load a number
  cmp       eax, 3                                              ; the second one is smaller
  cmp       eax, 10                                             ; both are equal
  cmp       eax, 25                                             ; the second one is larger
  ret                                                           ; return to Windows
