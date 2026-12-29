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
; @brief   Gives 1 if 5 is smaller than 9.
;
; @details The order matters, because xor sets flags too.
;
; @param   None
; @retval  eax  the number 1
;
main:
.main_Start:
  mov       ecx, 5                                              ; load the first number
  xor       eax, eax                                            ; clear the answer
  cmp       ecx, 9                                              ; compare it with 9
  setc      al                                                  ; 1 if it was smaller
  ret                                                           ; return to Windows
