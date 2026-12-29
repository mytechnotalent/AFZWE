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

default rel                                                     ; addresses are relative to rip

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Shots:
  dd        50                                                  ; shots at the start

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Fires eight shots.
;
; @details The subtraction works in memory directly.
;
; @param   None
; @retval  eax  the number 42
;
main:
.main_Start:
  sub       dword [Shots], 8                                    ; fire eight shots
  mov       eax, [Shots]                                        ; load what is left
  ret                                                           ; return to Windows
