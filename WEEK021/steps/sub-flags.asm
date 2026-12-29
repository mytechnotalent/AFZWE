;
; FILE: sub-flags.asm
;
; DESCRIPTION:
; Shows step by step what sub does.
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
  mov       eax, 5                                              ; load the first number
  sub       eax, 3                                              ; the second one is smaller
  mov       eax, 5                                              ; load it again
  sub       eax, 5                                              ; both are equal
  mov       eax, 5                                              ; load it again
  sub       eax, 7                                              ; the second one is larger
  ret                                                           ; return to Windows
