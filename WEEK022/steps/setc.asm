;
; FILE: setc.asm
;
; DESCRIPTION:
; Shows step by step what setc does.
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
  add       al, 100                                             ; it does not fit
  setc      cl                                                  ; write 1 if it did not fit
  add       al, 1                                               ; this one fits
  setc      dl                                                  ; write 1 if it did not fit
  ret                                                           ; return to Windows
