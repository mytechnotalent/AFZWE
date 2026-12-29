;
; FILE: round.asm
;
; DESCRIPTION:
; Lets three numbers walk in a circle.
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
; @brief   Moves three numbers in a circle.
;
; @details The box r8d keeps the first number safe.
;
; @param   None
; @retval  eax  the number 2
;
main:
.main_Start:
  mov       eax, 1                                              ; put 1 into eax
  mov       ecx, 2                                              ; put 2 into ecx
  mov       edx, 3                                              ; put 3 into edx
  mov       r8d, eax                                            ; keep a copy of eax in r8d
  mov       eax, ecx                                            ; copy ecx into eax
  mov       ecx, edx                                            ; copy edx into ecx
  mov       edx, r8d                                            ; copy the kept number into edx
  ret                                                           ; return to Windows
