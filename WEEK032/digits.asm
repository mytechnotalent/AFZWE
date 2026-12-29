;
; FILE: digits.asm
;
; DESCRIPTION:
; Solution: counts the digits of a number.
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
; @brief   Divides by 10 until nothing is left.
;
; @details Each division takes one digit off.
;
; @param   None
; @retval  eax  how many digits
;
main:
.main_Start:
  mov       eax, 90210                                          ; load the number
  mov       ecx, 10                                             ; load the divisor
  mov       r8d, 0                                              ; no digit is counted yet
.main_Next:
  xor       edx, edx                                            ; clear the upper half
  div       ecx                                                 ; take one digit off
  inc       r8d                                                 ; count it
  cmp       eax, 0                                              ; is anything left?
  jne       .main_Next                                          ; yes, go on
.main_Done:
  mov       eax, r8d                                            ; load the answer
  ret                                                           ; return to Windows
