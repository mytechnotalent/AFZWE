;
; FILE: jp.asm
;
; DESCRIPTION:
; Shows step by step what jp does.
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
Zero:
  dd        0.0                                                 ; nothing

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
  movss     xmm0, [Zero]                                        ; load 0
  divss     xmm0, xmm0                                          ; 0 divided by 0 is no number
  ucomiss   xmm0, xmm0                                          ; is it equal to itself?
  jp        .main_Nothing                                       ; it jumps if it is no number
  mov       ecx, 99                                             ; this line never runs
.main_Nothing:
  mov       ecx, 1                                              ; go on here
  ret                                                           ; return to Windows
