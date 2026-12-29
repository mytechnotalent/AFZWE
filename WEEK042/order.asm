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
; @brief   Adds all numbers from 1 to n.
;
; @details It calls itself with n - 1.
;
; @param   ecx  n
; @retval  eax  the sum
;
Sum:
.Sum_Start:
  mov       eax, 0                                              ; the answer for 0
  cmp       ecx, 0                                              ; is it the smallest case?
  je        .Sum_Done                                           ; yes, return at once
  push      rcx                                                 ; keep n
  dec       ecx                                                 ; load n - 1
  call      Sum                                                 ; solve the smaller task
  pop       rcx                                                 ; get n back
  add       eax, ecx                                            ; add n to the answer
.Sum_Done:
  ret                                                           ; return to caller

;
; @brief   Adds 4 + 3 + 2 + 1.
;
; @details The result goes straight to Windows.
;
; @param   None
; @retval  eax  the number 10
;
main:
.main_Start:
  mov       ecx, 4                                              ; load n
  call      Sum                                                 ; add
  ret                                                           ; return to Windows
