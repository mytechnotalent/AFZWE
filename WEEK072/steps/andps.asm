;
; FILE: andps.asm
;
; DESCRIPTION:
; Shows step by step what andps does.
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
  align     16                                                  ; andps needs a multiple of 16
NoSign:
  dd        0x7FFFFFFF, 0x7FFFFFFF, 0x7FFFFFFF, 0x7FFFFFFF      ; all bits but the sign
Angle:
  dd        -2.5                                                ; a number below zero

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
  movss     xmm0, [Angle]                                       ; load a number below zero
  andps     xmm0, [NoSign]                                      ; clear the highest bit
  ret                                                           ; return to Windows
