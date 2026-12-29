;
; FILE: order.asm
;
; DESCRIPTION:
; Exercise: the lines of this program are mixed in the book.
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
; @brief   Calculates 130.
;
; @details The number is doubled at the end.
;
; @param   None
; @retval  eax  the number 130
;
main:
.main_Start:
  mov       eax, 50                                             ; begin with 50
  add       eax, 25                                             ; add 25
  sub       eax, 10                                             ; subtract 10
  add       eax, eax                                            ; double it
  ret                                                           ; return to Windows
