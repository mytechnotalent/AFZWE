;
; FILE: pause.asm
;
; DESCRIPTION:
; Shows step by step what pause does.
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
  mov       eax, 3                                              ; rounds to wait
.main_Wait:
  pause                                                         ; rest a moment
  dec       eax                                                 ; one round less
  jnz       .main_Wait                                          ; wait again
  ret                                                           ; return to Windows
