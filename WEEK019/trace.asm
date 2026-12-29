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
; @brief   Calculates with two registers.
;
; @details Trace it on paper before you run it.
;
; @param   None
; @retval  eax  the last number
;
main:
.main_Start:
  mov       ecx, 3                                              ; load a number
  mov       eax, ecx                                            ; copy it
  add       eax, eax                                            ; double it
  add       eax, ecx                                            ; add the other one
  inc       ecx                                                 ; count up
  sub       eax, ecx                                            ; subtract the other one
  neg       ecx                                                 ; turn the sign around
  add       eax, ecx                                            ; add the other one
  ret                                                           ; return to Windows
