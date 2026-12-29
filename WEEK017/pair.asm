;
; FILE: pair.asm
;
; DESCRIPTION:
; Solution: builds one number from two bytes.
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
; @brief   Puts 1 and 44 next to each other.
;
; @details The upper byte is worth 256.
;
; @param   None
; @retval  eax  the number 300
;
main:
.main_Start:
  mov       eax, 0                                              ; clear all bits
  mov       ah, 1                                               ; load the upper byte
  mov       al, 44                                              ; load the lower byte
  ret                                                           ; return to Windows
