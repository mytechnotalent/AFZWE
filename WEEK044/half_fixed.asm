;
; FILE: half_fixed.asm
;
; DESCRIPTION:
; Solution: the repaired program.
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
; @brief   Halves the speed -8 and adds 10.
;
; @details sar keeps the sign.
;
; @param   None
; @retval  eax  the number 6
;
main:
.main_Start:
  mov       eax, -8                                             ; load the speed
  sar       eax, 1                                              ; halve it and keep the sign
  add       eax, 10                                             ; add the place
  ret                                                           ; return to Windows
