;
; FILE: birthday.asm
;
; DESCRIPTION:
; Gives the year of a birthday to Windows.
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
; @brief   Gives a year to Windows.
;
; @details The year stands in eax when the program ends.
;
; @param   None
; @retval  eax  the year
;
main:
.main_Start:
  mov       eax, 2014                                           ; put the year into eax
  ret                                                           ; return to Windows
