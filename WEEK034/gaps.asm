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
; @brief   Keeps a number safe on the stack.
;
; @details The calculation needs eax, but its number is needed later.
;
; @param   None
; @retval  eax  the number 50
;
main:
.main_Start:
  mov       eax, 8                                              ; load a number
  push      rax                                                 ; keep it safe
  mov       eax, 6                                              ; load another number
  imul      eax, eax, 7                                         ; calculate with it
  pop       rcx                                                 ; get the first number back
  add       eax, ecx                                            ; add it
  ret                                                           ; return to Windows
