;
; FILE: seven.asm
;
; DESCRIPTION:
; Solution: 7 times 13 without a multiplication.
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
; @brief   Calculates 7 times 13.
;
; @details 8 times is easy, and one 13 is too many.
;
; @param   None
; @retval  eax  the number 91
;
main:
.main_Start:
  mov       ecx, 13                                             ; load 13
  mov       eax, ecx                                            ; one time 13
  add       eax, eax                                            ; two times
  add       eax, eax                                            ; four times
  add       eax, eax                                            ; eight times
  sub       eax, ecx                                            ; one time less is seven
  ret                                                           ; return to Windows
