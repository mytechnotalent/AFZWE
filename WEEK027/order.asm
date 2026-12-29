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
; @brief   Gives what is left over from 47 divided by 5.
;
; @details The upper half must be cleared before div.
;
; @param   None
; @retval  eax  the number 2
;
main:
.main_Start:
  mov       eax, 47                                             ; load the number
  xor       edx, edx                                            ; clear the upper half
  mov       ecx, 5                                              ; load the divisor
  div       ecx                                                 ; divide
  mov       eax, edx                                            ; copy what is left over
  ret                                                           ; return to Windows
