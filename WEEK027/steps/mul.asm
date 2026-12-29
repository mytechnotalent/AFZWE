;
; FILE: mul.asm
;
; DESCRIPTION:
; Shows step by step what mul does.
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
  mov       eax, 3000000000                                     ; three billion
  mov       ecx, 2                                              ; the factor
  mul       ecx                                                 ; the result needs 33 bits
  mov       eax, 7                                              ; a small number
  mul       ecx                                                 ; the result fits
  ret                                                           ; return to Windows
