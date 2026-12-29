;
; FILE: path.asm
;
; DESCRIPTION:
; Exercise: follow the path through this program.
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
; @brief   Turns one number into another one.
;
; @details Follow it on paper with four different numbers.
;
; @param   None
; @retval  eax  the new number
;
main:
.main_Start:
  mov       eax, 7                                              ; load the number
  cmp       eax, 10                                             ; compare it with 10
  jge       .main_Large                                         ; branch if greater or equal
  add       eax, 10                                             ; make it larger
  jmp       .main_Done                                          ; skip the other part
.main_Large:
  cmp       eax, 20                                             ; compare it with 20
  je        .main_Done                                          ; branch if equal
  sub       eax, 5                                              ; make it smaller
.main_Done:
  ret                                                           ; return to Windows
