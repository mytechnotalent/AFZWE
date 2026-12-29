;
; FILE: setz.asm
;
; DESCRIPTION:
; Shows step by step what setz and sete do.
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
  mov       ecx, 5                                              ; load a number
  sub       ecx, 5                                              ; the result is 0
  setz      al                                                  ; write 1 if it is 0
  sub       ecx, 1                                              ; the result is not 0
  setz      dl                                                  ; write 1 if it is 0
  ret                                                           ; return to Windows
