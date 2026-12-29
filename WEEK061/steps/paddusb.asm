;
; FILE: paddusb.asm
;
; DESCRIPTION:
; Shows step by step what paddusb does.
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
Pixel:
  db        100, 230, 0, 255, 0, 0, 0, 0                        ; 16 bytes
  db        0, 0, 0, 0, 0, 0, 0, 0                              ; the other half
Light:
  db        50, 50, 50, 50, 0, 0, 0, 0                          ; 16 more
  db        0, 0, 0, 0, 0, 0, 0, 0                              ; the other half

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
  movdqu    xmm0, [Pixel]                                       ; load four colors
  movdqu    xmm1, [Light]                                       ; load how much to add
  paddusb   xmm0, xmm1                                          ; add 16 bytes at once
  ret                                                           ; return to Windows
