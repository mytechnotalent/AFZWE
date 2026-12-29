;
; FILE: xchg.asm
;
; DESCRIPTION:
; Shows step by step what xchg does.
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
Door:
  dd        0                                                   ; 0 is open, 1 is closed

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
  mov       eax, 1                                              ; 1 means closed
  xchg      eax, [Door]                                         ; swap with the memory
  mov       eax, 1                                              ; try it again
  xchg      eax, [Door]                                         ; swap again
  ret                                                           ; return to Windows
