;
; FILE: fixed.asm
;
; DESCRIPTION:
; The broken program without its three mistakes.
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
; @brief   Gives 12 to Windows.
;
; @details The number goes through ecx.
;
; @param   None
; @retval  eax  the number 12
;
main:
.main_Start:
  mov       ecx, 12                                             ; put 12 into ecx
  mov       eax, ecx                                            ; copy ecx into eax
  ret                                                           ; return to Windows
