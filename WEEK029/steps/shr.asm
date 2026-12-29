;
; FILE: shr.asm
;
; DESCRIPTION:
; Shows step by step what shr does.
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
  mov       eax, 13                                             ; binary 1101
  shr       eax, 1                                              ; move by 1 place
  shr       eax, 1                                              ; move by 1 place
  shr       eax, 2                                              ; move by 2 places
  ret                                                           ; return to Windows
