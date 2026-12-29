;
; FILE: minss.asm
;
; DESCRIPTION:
; Shows step by step what minss does.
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
Ball:
  dd        830.0                                               ; outside on the right
Inside:
  dd        120.0                                               ; inside
Edge:
  dd        800.0                                               ; the edge of the window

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
  movss     xmm0, [Ball]                                        ; load the place of the ball
  minss     xmm0, [Edge]                                        ; compare with the edge
  movss     xmm0, [Inside]                                      ; load another place
  minss     xmm0, [Edge]                                        ; compare with the edge
  ret                                                           ; return to Windows
