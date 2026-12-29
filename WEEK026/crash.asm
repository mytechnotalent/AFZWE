;
; FILE: crash.asm
;
; DESCRIPTION:
; Divides by zero. The processor refuses.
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
; @brief   Divides 10 by 0.
;
; @details The program is ended at the instruction div.
;
; @param   None
; @retval  None
;
main:
.main_Start:
  mov       eax, 10                                             ; load 10
  xor       edx, edx                                            ; clear the upper half
  xor       ecx, ecx                                            ; load 0
  div       ecx                                                 ; divide by 0
  ret                                                           ; never happens
