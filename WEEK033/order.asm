;
; FILE: order.asm
;
; DESCRIPTION:
; Exercise: the lines of this program are mixed in the book.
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
; @brief   Swaps eax and ecx with the stack.
;
; @details What is pushed last comes off first.
;
; @param   None
; @retval  eax  the number 9
;
main:
.main_Start:
  mov       eax, 4                                              ; load the first number
  mov       ecx, 9                                              ; load the second number
  push      rax                                                 ; put the first one on the stack
  push      rcx                                                 ; put the second one on top
  pop       rax                                                 ; take the second one into rax
  pop       rcx                                                 ; take the first one into rcx
  ret                                                           ; return to Windows
