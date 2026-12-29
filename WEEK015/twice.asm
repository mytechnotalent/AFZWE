;
; FILE: twice.asm
;
; DESCRIPTION:
; Puts two numbers into the same box.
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
; @brief   Shows that a box holds only one number.
;
; @details The second number replaces the first one.
;
; @param   None
; @retval  eax  the last number
;
main:
.main_Start:
  mov       eax, 5                                              ; put 5 into eax
  mov       eax, 9                                              ; put 9 into eax
  ret                                                           ; return to Windows
