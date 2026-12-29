;
; FILE: movsd.asm
;
; DESCRIPTION:
; Shows step by step what movsd, mulsd and cvttsd2si do.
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
  dq        1.5                                                 ; a double has eight bytes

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
  movsd     xmm0, [Number]                                      ; load a double
  mulsd     xmm0, [Number]                                      ; multiply doubles
  cvttsd2si eax, xmm0                                           ; cut off and make it whole
  ret                                                           ; return to Windows
