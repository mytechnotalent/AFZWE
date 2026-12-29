;
; FILE: add-flags.asm
;
; DESCRIPTION:
; Shows step by step what add does.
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
  mov       al, 200                                             ; load a byte
  add       al, 100                                             ; 300 does not fit
  mov       al, 100                                             ; load another one
  add       al, 100                                             ; 200 does not fit with a sign
  mov       al, 255                                             ; the largest byte
  add       al, 1                                               ; the result is 0
  ret                                                           ; return to Windows
