;
; FILE: evens.asm
;
; DESCRIPTION:
; Solution: adds all even numbers up to 20.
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
; @brief   Adds 2 + 4 + 6 and so on.
;
; @details The counter makes steps of 2.
;
; @param   None
; @retval  eax  the sum
;
main:
.main_Start:
  mov       eax, 0                                              ; nothing is added yet
  mov       ecx, 2                                              ; begin with 2
.main_Next:
  add       eax, ecx                                            ; add the counter
  add       ecx, 2                                              ; go to the next even number
  cmp       ecx, 20                                             ; compare with the last one
  jle       .main_Next                                          ; repeat until all are added
  ret                                                           ; return to Windows
