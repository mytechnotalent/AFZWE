;
; FILE: jae.asm
;
; DESCRIPTION:
; Shows step by step what jae and jnc do.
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
  mov       eax, 5                                              ; load a number
  cmp       eax, 6                                              ; compare
  jae       .main_Skip                                          ; not true, so it goes on
  cmp       eax, 5                                              ; compare with another number
  jae       .main_Skip                                          ; true, so it jumps
  mov       ecx, 99                                             ; this line never runs
.main_Skip:
  mov       ecx, 1                                              ; go on here
  ret                                                           ; return to Windows
