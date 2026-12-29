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
; @brief   Adds the numbers 1 to 10.
;
; @details jle also runs the round with 10.
;
; @param   None
; @retval  eax  the number 55
;
main:
.main_Start:
  mov       eax, 0                                              ; nothing is added yet
  mov       ecx, 1                                              ; begin with 1
.main_Next:
  add       eax, ecx                                            ; add the counter
  inc       ecx                                                 ; count
  cmp       ecx, 10                                             ; compare with the last number
  jle       .main_Next                                          ; repeat until 10 is added
  ret                                                           ; return to Windows
