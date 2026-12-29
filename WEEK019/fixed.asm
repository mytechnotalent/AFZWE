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
; @brief   Calculates 100 - 35 + 25.
;
; @details The number that gets smaller comes first.
;
; @param   None
; @retval  eax  the number 90
;
main:
.main_Start:
  mov       eax, 100                                            ; load the health
  mov       ecx, 35                                             ; load the damage
  sub       eax, ecx                                            ; subtract the damage
  add       eax, 25                                             ; add the medicine
  ret                                                           ; return to Windows
