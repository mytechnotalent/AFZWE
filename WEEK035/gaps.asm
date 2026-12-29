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
; @brief   Doubles a number.
;
; @details It touches no other register.
;
; @param   ecx  the number
; @retval  eax  the double
;
Double:
.Double_Calculate:
  mov       eax, ecx                                            ; copy the number
  add       eax, eax                                            ; double it
  ret                                                           ; return to caller

;
; @brief   Doubles 5 two times.
;
; @details The result of the first call is the input of the second one.
;
; @param   None
; @retval  eax  the number 20
;
main:
.main_Start:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, 5                                              ; load the number
  call      Double                                              ; two times 5
  mov       ecx, eax                                            ; hand the result on
  call      Double                                              ; two times 10
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
