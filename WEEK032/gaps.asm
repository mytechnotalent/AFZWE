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
; @brief   Multiplies 6 by 7 with additions only.
;
; @details It adds 7 six times.
;
; @param   None
; @retval  eax  the product
;
main:
.main_Start:
  mov       eax, 0                                              ; nothing is added yet
  mov       ecx, 0                                              ; no round is done yet
.main_Next:
  add       eax, 7                                              ; add 7 once more
  inc       ecx                                                 ; count the round
  cmp       ecx, 6                                              ; compare with the number of rounds
  jl        .main_Next                                          ; repeat for all rounds
  ret                                                           ; return to Windows
