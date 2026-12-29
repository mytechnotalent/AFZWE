;
; FILE: first.asm
;
; DESCRIPTION:
; My first program. It gives the number 42 to Windows and stops.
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
; @brief   Gives a number to Windows.
;
; @details Windows reads eax when the program ends.
;
; @param   None
; @retval  eax  the number 42
;
main:
.main_Start:
  mov       eax, 42                                             ; put 42 into the box eax
  ret                                                           ; return to Windows
