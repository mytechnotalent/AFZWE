;
; FILE: sets.asm
;
; DESCRIPTION:
; Shows step by step what sets does.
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
  mov       ecx, 3                                              ; load the health
  sub       ecx, 10                                             ; a hard hit
  sets      al                                                  ; write 1 if it is below 0
  add       ecx, 50                                             ; a medicine
  sets      dl                                                  ; write 1 if it is below 0
  ret                                                           ; return to Windows
