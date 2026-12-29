;
; FILE: chain.asm
;
; DESCRIPTION:
; Sends the number 77 through three boxes.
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
; @brief   Copies a number from box to box.
;
; @details The number 77 is written only once.
;
; @param   None
; @retval  eax  the number 77
;
main:
.main_Start:
  mov       edx, 77                                             ; put 77 into edx
  mov       ecx, edx                                            ; copy edx into ecx
  mov       eax, ecx                                            ; copy ecx into eax
  ret                                                           ; return to Windows
