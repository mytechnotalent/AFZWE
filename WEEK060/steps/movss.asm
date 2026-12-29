;
; FILE: movss.asm
;
; DESCRIPTION:
; Shows step by step what movss does.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 27, 2026
; UPDATE DATE: December 27, 2026
;

default rel                                                     ; addresses are relative to rip

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Speed:
  dd        2.5                                                 ; a float in memory
Place:
  dd        0.0                                                 ; room for a result

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   A few steps to watch in the debugger.
;
; @details Go through them one at a time and look at the registers.
;
; @param   None
; @retval  eax  does not matter here
;
main:
.main_Steps:
  movss     xmm0, [Speed]                                       ; load a float
  movss     xmm1, xmm0                                          ; copy it
  movss     [Place], xmm1                                       ; store it
  ret                                                           ; return to Windows
