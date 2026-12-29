;
; FILE: maxps.asm
;
; DESCRIPTION:
; Shows step by step what maxps does.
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
  align     16                                                  ; movaps needs a multiple of 16
Left:
  dd        9.0, 2.0, 7.0, 4.0                                  ; four floats
Right:
  dd        5.0, 6.0, 1.0, 8.0                                  ; four more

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
  movaps    xmm0, [Left]                                        ; load four floats
  movaps    xmm1, [Right]                                       ; load four more
  maxps     xmm0, xmm1                                          ; all at once
  ret                                                           ; return to Windows
