;
; FILE: cvttss2si.asm
;
; DESCRIPTION:
; Shows step by step what cvttss2si and cvtss2si do.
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
Number:
  dd        2.75                                                ; above zero
Below:
  dd        -2.75                                               ; below zero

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
  movss     xmm0, [Number]                                      ; load 2.75
  cvttss2si eax, xmm0                                           ; cut off
  cvtss2si  ecx, xmm0                                           ; round
  movss     xmm0, [Below]                                       ; load -2.75
  cvttss2si eax, xmm0                                           ; cut off
  cvtss2si  ecx, xmm0                                           ; round
  ret                                                           ; return to Windows
