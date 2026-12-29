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
; @brief   Subtracts two numbers.
;
; @details The order of the two numbers matters.
;
; @param   ecx  the first number
; @param   edx  the second number
; @retval  eax  the difference
;
Minus:
.Minus_Calculate:
  mov       eax, ecx                                            ; copy the first number
  sub       eax, edx                                            ; subtract the second one
  ret                                                           ; return to caller

;
; @brief   Calculates 50 - 8 with a function.
;
; @details Two of these lines may change their places.
;
; @param   None
; @retval  eax  the number 42
;
main:
.main_Start:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, 50                                             ; load the first number
  mov       edx, 8                                              ; load the second number
  call      Minus                                               ; subtract
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
