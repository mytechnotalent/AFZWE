;
; FILE: imul.asm
;
; DESCRIPTION:
; Shows step by step what imul does.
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
  mov       eax, 7                                              ; load the first number
  mov       ecx, -3                                             ; load the second number
  imul      eax, ecx                                            ; multiply both
  imul      edx, ecx, 10                                        ; ten times ecx into edx
  ret                                                           ; return to Windows
