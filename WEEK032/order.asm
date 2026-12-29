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
; @brief   Adds 5 + 4 + 3 + 2 + 1.
;
; @details The counter runs down to 0.
;
; @param   None
; @retval  eax  the sum
;
main:
.main_Start:
  mov       eax, 0                                              ; nothing is added yet
  mov       ecx, 5                                              ; begin with 5
.main_Next:
  add       eax, ecx                                            ; add the counter
  dec       ecx                                                 ; count down
  jnz       .main_Next                                          ; repeat until it is 0
  ret                                                           ; return to Windows
