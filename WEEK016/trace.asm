;
; FILE: trace.asm
;
; DESCRIPTION:
; Exercise: trace this program on paper.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

global main                                                     ; let the linker see main

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Moves numbers around.
;
; @details Trace it on paper before you run it.
;
; @param   None
; @retval  eax  the last number
;
main:
.main_Start:
  mov       eax, 1                                              ; load a number
  mov       ecx, eax                                            ; copy it
  mov       eax, 9                                              ; load another number
  mov       edx, eax                                            ; copy it
  mov       eax, ecx                                            ; copy the first one back
  ret                                                           ; return to Windows
