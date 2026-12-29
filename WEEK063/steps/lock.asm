;
; FILE: lock.asm
;
; DESCRIPTION:
; Shows step by step what lock does.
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
Counter:
  dd        5                                                   ; a number that many threads change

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
  lock      inc dword [Counter]                                 ; add 1, and nobody comes in between
  lock      inc dword [Counter]                                 ; and again
  ret                                                           ; return to Windows
