;
; FILE: add-memory.asm
;
; DESCRIPTION:
; Shows step by step what add does.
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
  dd        100                                                 ; a number in memory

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
  add       dword [Number], 5                                   ; add directly in memory
  inc       dword [Number]                                      ; add 1 in memory
  mov       eax, [Number]                                       ; load the result
  ret                                                           ; return to Windows
