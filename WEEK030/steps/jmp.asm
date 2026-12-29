;
; FILE: jmp.asm
;
; DESCRIPTION:
; Shows step by step what jmp does.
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
  mov       eax, 1                                              ; load a number
  jmp       .main_Far                                           ; go on at another place
  mov       eax, 99                                             ; this line never runs
.main_Far:
  add       eax, 1                                              ; go on here
  ret                                                           ; return to Windows
