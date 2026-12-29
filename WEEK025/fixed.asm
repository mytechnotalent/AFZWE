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

default rel                                                     ; addresses are relative to rip

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Health:
  dd        100                                                 ; health at the start

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Takes 30 from the health.
;
; @details The new number must go back into memory.
;
; @param   None
; @retval  eax  the number 70
;
main:
.main_Start:
  mov       eax, [Health]                                       ; load the health
  sub       eax, 30                                             ; subtract the damage
  mov       [Health], eax                                       ; store the new health
  mov       eax, [Health]                                       ; load the new health
  ret                                                           ; return to Windows
