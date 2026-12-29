;
; FILE: swap.asm
;
; DESCRIPTION:
; Swaps the numbers of two boxes with the help of a third box.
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
; @brief   Swaps eax and ecx.
;
; @details The box edx keeps one number safe during the swap.
;
; @param   None
; @retval  eax  the number that was in ecx
;
main:
.main_Start:
  mov       eax, 10                                             ; put 10 into eax
  mov       ecx, 20                                             ; put 20 into ecx
  mov       edx, eax                                            ; keep a copy of eax in edx
  mov       eax, ecx                                            ; copy ecx into eax
  mov       ecx, edx                                            ; copy the kept number into ecx
  ret                                                           ; return to Windows
