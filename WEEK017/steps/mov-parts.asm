;
; FILE: mov-parts.asm
;
; DESCRIPTION:
; Shows step by step what mov and the parts of a register do.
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
  mov       rax, -1                                             ; all 64 bits are 1
  mov       al, 0                                               ; change the lowest byte
  mov       ax, 0                                               ; change the lowest two bytes
  mov       eax, 5                                              ; change the lower half
  ret                                                           ; return to Windows
