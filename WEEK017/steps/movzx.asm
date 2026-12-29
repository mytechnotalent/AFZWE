;
; FILE: movzx.asm
;
; DESCRIPTION:
; Shows step by step what movzx does.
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
  mov       eax, -1                                             ; every bit of eax is 1
  mov       cl, 200                                             ; a small number in one byte
  movzx     eax, cl                                             ; make it large, with zeros in front
  ret                                                           ; return to Windows
