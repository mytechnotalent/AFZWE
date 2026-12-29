;
; FILE: twins_fixed.asm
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
; @brief   Calculates 10 + 8 + 6 + 4 + 2.
;
; @details The start stands before the loop, and the step is 2.
;
; @param   None
; @retval  eax  the number 30
;
main:
.main_Start:
  mov       ecx, 10                                             ; begin with 10
  xor       eax, eax                                            ; nothing is added yet
.main_Next:
  add       eax, ecx                                            ; add the number
  sub       ecx, 2                                              ; go to the next even number
  jnz       .main_Next                                          ; repeat until it is 0
  ret                                                           ; return to Windows
