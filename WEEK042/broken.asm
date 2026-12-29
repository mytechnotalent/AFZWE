;
; FILE: broken.asm
;
; DESCRIPTION:
; Exercise: this program has a mistake. Find it.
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
; @brief   Should add all numbers from 1 to n.
;
; @details It never comes to an end.
;
; @param   ecx  n
; @retval  eax  the sum
;
Sum:
.Sum_Start:
  push      rcx                                                 ; keep n
  dec       ecx                                                 ; load n - 1
  call      Sum                                                 ; solve the smaller task
  pop       rcx                                                 ; get n back
  add       eax, ecx                                            ; add n to the answer
  ret                                                           ; return to caller

;
; @brief   Should add 4 + 3 + 2 + 1.
;
; @details The stack is full after a moment.
;
; @param   None
; @retval  eax  should be 10
;
main:
.main_Start:
  mov       ecx, 4                                              ; load n
  call      Sum                                                 ; add
  ret                                                           ; return to Windows
