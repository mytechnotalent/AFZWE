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
; @brief   Puts two groups of four bits together.
;
; @details 5 is the upper group, and 10 is the lower one.
;
; @param   None
; @retval  eax  the number 90
;
main:
.main_Start:
  mov       eax, 5                                              ; load the upper group
  shl       eax, 4                                              ; make room
  or        eax, 10                                             ; put the lower group in
  ret                                                           ; return to Windows
