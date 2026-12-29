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

default rel                                                     ; addresses are relative to rip

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Score:
  dd        90                                                  ; points at the start

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds a bonus and doubles the score.
;
; @details The score lies in memory.
;
; @param   None
; @retval  eax  the number 200
;
main:
.main_Start:
  mov       eax, [Score]                                        ; load the score
  add       eax, 10                                             ; add the bonus
  mov       [Score], eax                                        ; store the score
  add       eax, [Score]                                        ; add the stored score
  ret                                                           ; return to Windows
