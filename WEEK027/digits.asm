;
; FILE: digits.asm
;
; DESCRIPTION:
; Solution: adds the digits of 507.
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
; @brief   Adds 5, 0 and 7.
;
; @details Each division by 10 leaves one digit over.
;
; @param   None
; @retval  eax  the number 12
;
main:
.main_Start:
  mov       eax, 507                                            ; load the number
  mov       ecx, 10                                             ; load the divisor
.main_Digits:
  xor       edx, edx                                            ; clear the upper half
  div       ecx                                                 ; take the last digit off
  mov       r8d, edx                                            ; begin the sum with it
  xor       edx, edx                                            ; clear the upper half
  div       ecx                                                 ; take the next digit off
  add       r8d, edx                                            ; add it
  add       r8d, eax                                            ; add the first digit
  mov       eax, r8d                                            ; copy the sum
  ret                                                           ; return to Windows
