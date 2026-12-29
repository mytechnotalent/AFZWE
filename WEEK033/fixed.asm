;
; FILE: fixed.asm
;
; DESCRIPTION:
; Solution: the repaired program.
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
; @brief   Gives 7 to Windows.
;
; @details Every push has its pop.
;
; @param   None
; @retval  eax  the number 7
;
main:
.main_Start:
  mov       eax, 7                                              ; load a number
  push      rax                                                 ; keep it safe
  mov       ecx, 3                                              ; do something else
  add       ecx, eax                                            ; and something more
  pop       rax                                                 ; take it off again
  ret                                                           ; return to Windows
