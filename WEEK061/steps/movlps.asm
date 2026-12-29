;
; FILE: movlps.asm
;
; DESCRIPTION:
; Shows step by step what movlps does.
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
  dd        1.0, 2.0, 3.0, 4.0                                  ; four floats
Place:
  dd        0.0, 0.0, 0.0, 0.0                                  ; room for four floats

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
  movlps    [Place], xmm0                                       ; store only the lower two
  ret                                                           ; return to Windows
