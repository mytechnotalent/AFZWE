;
; FILE: price_fixed.asm
;
; DESCRIPTION:
; Solution: the repaired program.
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
; @brief   Calculates 3 times 250 cents.
;
; @details 32 bits have enough room.
;
; @param   None
; @retval  eax  the number 750
;
main:
.main_Start:
  mov       eax, 250                                            ; load the price
  mov       ecx, 3                                              ; load how many
  imul      eax, ecx                                            ; multiply
  ret                                                           ; return to Windows
