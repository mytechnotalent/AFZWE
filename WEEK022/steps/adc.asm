;
; FILE: adc.asm
;
; DESCRIPTION:
; Shows step by step what adc does.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 27, 2026
; UPDATE DATE: December 27, 2026
;

global main                                                     ; let the linker see main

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
  mov       eax, -1                                             ; lower half: all bits are 1
  mov       edx, 0                                              ; upper half
  add       eax, 1                                              ; the lower half wraps
  adc       edx, 0                                              ; the carry goes into the upper half
  ret                                                           ; return to Windows
