;
; FILE: sub.asm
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
  mov       eax, 10                                             ; load the first number
  mov       ecx, 3                                              ; load the second number
  sub       eax, ecx                                            ; subtract the second one
  sub       eax, 7                                              ; subtract a number
  ret                                                           ; return to Windows
