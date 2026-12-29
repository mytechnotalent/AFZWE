;
; FILE: broken.asm
;
; DESCRIPTION:
; A program with three mistakes. Can you find them?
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
; @brief   Should give 12 to Windows.
;
; @details NASM finds two of the mistakes. You must find the third one.
;
; @param   None
; @retval  eax  the number 12
;
main:
.main_Start:
  mvo       ecx, 12                                             ; put 12 into ecx
  mov       eax ecx                                             ; copy ecx into eax
