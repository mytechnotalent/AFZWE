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
; @brief   Calculates 12 times 9 minus 8.
;
; @details The product fits into 32 bits easily.
;
; @param   None
; @retval  eax  the number 100
;
main:
.main_Start:
  mov       eax, 12                                             ; load the first number
  mov       ecx, 9                                              ; load the second number
  imul      eax, ecx                                            ; multiply
  sub       eax, 8                                              ; subtract 8
  ret                                                           ; return to Windows
