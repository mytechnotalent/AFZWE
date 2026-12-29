;
; FILE: warm.asm
;
; DESCRIPTION:
; Solution: a cold night and a warm morning.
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
; @brief   Begins with -12 degrees in one byte.
;
; @details It gets 9 degrees warmer, two times.
;
; @param   None
; @retval  eax  the number 6
;
main:
.main_Start:
  mov       cl, -12                                             ; load the temperature
  movsx     eax, cl                                             ; widen it and keep the sign
  add       eax, 9                                              ; first hour
  add       eax, 9                                              ; second hour
  ret                                                           ; return to Windows
