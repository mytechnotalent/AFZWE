;
; FILE: copy.asm
;
; DESCRIPTION:
; Copies a number from one box to another.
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
; @brief   Shows that mov copies.
;
; @details A change of ecx after the copy does not change eax.
;
; @param   None
; @retval  eax  the copied number
;
main:
.main_Start:
  mov       ecx, 30                                             ; put 30 into ecx
  mov       eax, ecx                                            ; copy ecx into eax
  mov       ecx, 99                                             ; put 99 into ecx
  ret                                                           ; return to Windows
