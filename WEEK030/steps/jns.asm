;
; FILE: jns.asm
;
; DESCRIPTION:
; Shows step by step what jns does.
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
  mov       eax, 1                                              ; load a counter
  sub       eax, 2                                              ; now it is below 0
  jns       .main_Alive                                         ; below 0, so it goes on
  add       eax, 5                                              ; now it is above 0
  jns       .main_Alive                                         ; not below 0, so it jumps
  mov       ecx, 99                                             ; this line never runs
.main_Alive:
  mov       ecx, 1                                              ; go on here
  ret                                                           ; return to Windows
