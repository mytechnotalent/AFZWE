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
; @brief   Calculates (40 + 20) - (10 + 8).
;
; @details The second bracket needs a register of its own.
;
; @param   None
; @retval  eax  the number 42
;
main:
.main_Start:
  mov       eax, 40                                             ; first number of bracket 1
  add       eax, 20                                             ; finish bracket 1
  mov       ecx, 10                                             ; first number of bracket 2
  add       ecx, 8                                              ; finish bracket 2
  sub       eax, ecx                                            ; bracket 1 minus bracket 2
  ret                                                           ; return to Windows
