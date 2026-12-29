;
; FILE: largest.asm
;
; DESCRIPTION:
; Solution: finds the largest of three numbers.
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
; @brief   Gives the largest number to Windows.
;
; @details eax always holds the largest number so far.
;
; @param   None
; @retval  eax  the largest number
;
main:
.main_Start:
  mov       eax, 17                                             ; load the first number
  mov       ecx, 42                                             ; load the second number
  mov       edx, 23                                             ; load the third number
.main_Second:
  cmp       ecx, eax                                            ; is the second one larger?
  jle       .main_Third                                         ; no, go on
  mov       eax, ecx                                            ; yes, keep it
.main_Third:
  cmp       edx, eax                                            ; is the third one larger?
  jle       .main_Done                                          ; no, go on
  mov       eax, edx                                            ; yes, keep it
.main_Done:
  ret                                                           ; return to Windows
