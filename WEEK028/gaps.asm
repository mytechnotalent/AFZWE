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
; @brief   Takes the middle digit out of 0x7C5.
;
; @details Shift first, then keep four bits.
;
; @param   None
; @retval  eax  the digit C, which is 12
;
main:
.main_Start:
  mov       eax, 0x7C5                                          ; load the number
  shr       eax, 4                                              ; move the digit to the right end
  and       eax, 15                                             ; keep only four bits
  ret                                                           ; return to Windows
