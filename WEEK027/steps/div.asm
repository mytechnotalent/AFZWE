;
; FILE: div.asm
;
; DESCRIPTION:
; Shows step by step what div does.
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
  mov       eax, 17                                             ; load the number
  mov       edx, 0                                              ; the upper half must be 0
  mov       ecx, 5                                              ; load the divisor
  div       ecx                                                 ; divide
  ret                                                           ; return to Windows
