;
; FILE: calculator.asm
;
; DESCRIPTION:
; Solution: a calculator with a stack.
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
; @brief   Calculates 5 3 + 2 * 4 -, which is (5 + 3) * 2 - 4.
;
; @details Numbers are pushed. A sign takes two and pushes one.
;
; @param   None
; @retval  eax  the result
;
main:
.main_Start:
  push      5                                                   ; the number 5
  push      3                                                   ; the number 3
.main_Plus:
  pop       rcx                                                 ; take the second number
  pop       rax                                                 ; take the first number
  add       rax, rcx                                            ; add them
  push      rax                                                 ; put the result back
  push      2                                                   ; the number 2
.main_Times:
  pop       rcx                                                 ; take the second number
  pop       rax                                                 ; take the first number
  imul      rax, rcx                                            ; multiply them
  push      rax                                                 ; put the result back
  push      4                                                   ; the number 4
.main_Minus:
  pop       rcx                                                 ; take the second number
  pop       rax                                                 ; take the first number
  sub       rax, rcx                                            ; subtract them
  ret                                                           ; return to Windows
