;
; FILE: long.asm
;
; DESCRIPTION:
; Exercise: which lines of this program are not needed?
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
; @brief   Gives 6 to Windows.
;
; @details Four of the lines change nothing in the end.
;
; @param   None
; @retval  eax  the number 6
;
main:
.main_Start:
  mov       ecx, 5                                              ; load a number
  mov       edx, 6                                              ; load a number
  mov       eax, ecx                                            ; copy a number
  mov       ecx, 9                                              ; load a number
  mov       eax, edx                                            ; copy a number
  mov       edx, 1                                              ; load a number
  ret                                                           ; return to Windows
