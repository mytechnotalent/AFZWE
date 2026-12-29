;
; FILE: cvtsi2ss.asm
;
; DESCRIPTION:
; Shows step by step what cvtsi2ss does.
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
Half:
  dd        0.5                                                 ; one half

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
  mov       eax, 7                                              ; load a whole number
  cvtsi2ss  xmm0, eax                                           ; make a float
  addss     xmm0, [Half]                                        ; now there is a place for a half
  ret                                                           ; return to Windows
