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
; @brief   Gives the average of 10, 20 and 60.
;
; @details The third number was still in edx.
;
; @param   None
; @retval  eax  the number 30
;
main:
.main_Start:
  mov       eax, 10                                             ; load the first number
  mov       ecx, 20                                             ; load the second number
  mov       edx, 60                                             ; load the third number
  add       eax, ecx                                            ; add the second number
  add       eax, edx                                            ; add the third number
  xor       edx, edx                                            ; clear the upper half
  mov       ecx, 3                                              ; three numbers
  div       ecx                                                 ; divide the sum
  ret                                                           ; return to Windows
