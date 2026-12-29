;
; FILE: gaps.asm
;
; DESCRIPTION:
; Exercise: this program has gaps in the book.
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
; @brief   Takes the second byte out of a number.
;
; @details The second byte has a name of its own.
;
; @param   None
; @retval  eax  the second byte
;
main:
.main_Start:
  mov       ecx, 0x1234                                         ; load two bytes
  movzx     eax, ch                                             ; copy the upper one of the two
  ret                                                           ; return to Windows
