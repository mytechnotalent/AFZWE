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
; @brief   Divides, multiplies and divides again.
;
; @details div changes two registers.
;
; @param   None
; @retval  eax  the last number
;
main:
.main_Start:
  mov       eax, 29                                             ; load a number
  mov       ecx, 8                                              ; load the divisor
  xor       edx, edx                                            ; clear the upper half
  div       ecx                                                 ; divide
  imul      eax, edx                                            ; multiply both results
  add       eax, ecx                                            ; add 8
  xor       edx, edx                                            ; clear the upper half
  div       ecx                                                 ; divide
  mov       eax, edx                                            ; copy what is left over
  ret                                                           ; return to Windows
