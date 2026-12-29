;
; FILE: ucomiss.asm
;
; DESCRIPTION:
; Shows step by step what comiss and ucomiss do.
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
Small:
  dd        1.5                                                 ; the smaller number
Large:
  dd        2.5                                                 ; the larger number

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
  movss     xmm0, [Small]                                       ; load 1.5
  comiss    xmm0, [Large]                                       ; compare with 2.5
  comiss    xmm0, [Small]                                       ; compare with itself
  movss     xmm0, [Large]                                       ; load 2.5
  ucomiss   xmm0, [Small]                                       ; compare with 1.5
  ret                                                           ; return to Windows
