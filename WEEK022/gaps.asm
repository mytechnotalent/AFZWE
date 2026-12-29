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
; @brief   Gives 1 if ecx is 7.
;
; @details The zero flag knows the answer.
;
; @param   None
; @retval  eax  the number 1
;
main:
.main_Start:
  mov       ecx, 7                                              ; load the number
  xor       eax, eax                                            ; clear the answer
  cmp       ecx, 7                                              ; compare it with 7
  setz      al                                                  ; 1 if both are equal
  ret                                                           ; return to Windows
