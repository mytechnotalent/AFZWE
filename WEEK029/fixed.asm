;
; FILE: fixed.asm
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
; @brief   Rounds 200 down to a multiple of 64.
;
; @details The lowest six bits must become 0.
;
; @param   None
; @retval  eax  the number 192
;
main:
.main_Start:
  mov       eax, 200                                            ; load the place
  and       eax, ~63                                            ; round it down
  ret                                                           ; return to Windows
