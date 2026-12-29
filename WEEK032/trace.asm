;
; FILE: trace.asm
;
; DESCRIPTION:
; Exercise: trace this program on paper.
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
; @brief   Doubles a number again and again.
;
; @details Write one row for each round.
;
; @param   None
; @retval  eax  the last number
;
main:
.main_Start:
  mov       eax, 3                                              ; load the first number
  mov       ecx, 0                                              ; no round is done yet
.main_Next:
  add       eax, eax                                            ; double the number
  inc       ecx                                                 ; count the round
  cmp       eax, 40                                             ; compare with the limit
  jl        .main_Next                                          ; repeat while it is less
  ret                                                           ; return to Windows
