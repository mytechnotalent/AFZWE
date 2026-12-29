;
; FILE: answer.asm
;
; DESCRIPTION:
; Solution: is 19 + 23 equal to 42?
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
; @brief   Checks an addition.
;
; @details The answer is 1 for yes and 0 for no.
;
; @param   None
; @retval  eax  the number 1
;
main:
.main_Start:
  mov       ecx, 19                                             ; load the first number
  add       ecx, 23                                             ; add the second number
  xor       eax, eax                                            ; clear the answer
  cmp       ecx, 42                                             ; compare the sum with 42
  setz      al                                                  ; 1 if both are equal
  ret                                                           ; return to Windows
