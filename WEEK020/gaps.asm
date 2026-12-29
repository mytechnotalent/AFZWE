;
; FILE: gaps.asm
;
; DESCRIPTION:
; Exercise: this program has gaps in the book.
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
; @brief   Adds 20 to a temperature of -7.
;
; @details The temperature is only one byte.
;
; @param   None
; @retval  eax  the number 13
;
main:
.main_Start:
  mov       cl, -7                                              ; load the temperature
  movsx     eax, cl                                             ; widen it and keep the sign
  add       eax, 20                                             ; it gets 20 degrees warmer
  ret                                                           ; return to Windows
