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
; @brief   Gives 1 if a number is odd, else 0.
;
; @details An odd number has its lowest bit set.
;
; @param   None
; @retval  eax  1 or 0
;
main:
.main_Start:
  mov       ecx, 37                                             ; load the number
  mov       eax, 1                                              ; expect that it is odd
  test      ecx, 1                                              ; look at the lowest bit
  jnz       .main_Done                                          ; branch if the bit is set
  mov       eax, 0                                              ; it is even
.main_Done:
  ret                                                           ; return to Windows
