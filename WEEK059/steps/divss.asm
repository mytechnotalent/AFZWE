;
; FILE: divss.asm
;
; DESCRIPTION:
; Shows step by step what divss does.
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
First:
  dd        7.0                                                 ; the first number
Second:
  dd        2.0                                                 ; the second number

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
  movss     xmm0, [First]                                       ; load the first number
  movss     xmm1, [Second]                                      ; load the second number
  divss     xmm0, xmm1                                          ; calculate
  ret                                                           ; return to Windows
